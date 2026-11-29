"""Interfaccia a turni per i backend Python, eseguita nel runtime selezionato."""
import argparse
import os
from pathlib import Path
from console_ui import chat_turn, clean, screen


def main():
    p = argparse.ArgumentParser()
    p.add_argument("engine", choices=["airllm", "exllamav3", "tensorrt", "unsloth"])
    p.add_argument("model")
    p.add_argument("--revision", default="main")
    args = p.parse_args()
    if args.engine in ("airllm", "unsloth"):
        if args.engine == "unsloth":
            # Le patch di Unsloth vanno caricate prima di Transformers.
            cache = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "llmos/unsloth"
            cache.mkdir(parents=True, exist_ok=True)
            os.environ.setdefault("UNSLOTH_COMPILE_LOCATION", str(cache))
            os.environ.setdefault("UNSLOTH_DISABLE_STATISTICS", "1")
            from unsloth import FastLanguageModel
            model, tokenizer = FastLanguageModel.from_pretrained(
                model_name=args.model, revision=args.revision, max_seq_length=2048,
                load_in_4bit=True, trust_remote_code=False, use_exact_model_name=True,
            )
            FastLanguageModel.for_inference(model)
        else:
            from airllm import AutoModel
            model = AutoModel.from_pretrained(args.model, clean_memory_per_layer=False)
            tokenizer = model.tokenizer
        import torch

        def reply(history):
            inputs = tokenizer.apply_chat_template(history, add_generation_prompt=True,
                                                   return_tensors="pt", return_dict=True).to(model.device)
            if args.engine == "unsloth" and inputs.input_ids.shape[1] + 192 > 2048:
                raise ValueError("Contesto pieno. Usa /nuova per ricominciare.")
            with torch.inference_mode():
                result = model.generate(**inputs, max_new_tokens=192, use_cache=True)
            tokens = getattr(result, "sequences", result)[0][inputs.input_ids.shape[1]:]
            return tokenizer.decode(tokens, skip_special_tokens=True)
    else:
        from transformers import AutoTokenizer
        if args.engine == "exllamav3":
            from huggingface_hub import snapshot_download
            from exllamav3 import Config, Model, Cache, Tokenizer, Generator
            path = args.model if Path(args.model).is_dir() else snapshot_download(args.model, revision=args.revision)
            config = Config.from_directory(path)
            model = Model.from_config(config)
            cache = Cache(model, max_num_tokens=4096)
            model.load(progressbar=True)
            generator = Generator(model=model, cache=cache, tokenizer=Tokenizer.from_config(config))
            tokenizer = AutoTokenizer.from_pretrained(path)

            def generate(prompt):
                return generator.generate(prompt=prompt, max_new_tokens=192, completion_only=True,
                                          encode_special_tokens=True, stop_conditions=config.eos_token_id_list)
        else:
            from tensorrt_llm import LLM, SamplingParams
            model = LLM(model=args.model, max_batch_size=1, max_seq_len=4096)
            tokenizer = AutoTokenizer.from_pretrained(args.model)

            def generate(prompt):
                return next(iter(model.generate([prompt], SamplingParams(max_tokens=192)))).outputs[0].text

        def reply(history):
            prompt = tokenizer.apply_chat_template(history, tokenize=False, add_generation_prompt=True)
            if len(tokenizer.encode(prompt)) + 192 > 4096:
                raise ValueError("Contesto pieno. Usa /nuova per ricominciare.")
            return generate(prompt)

    history = []
    title = f"{args.engine} · {args.model}"
    detail = "/nuova ricomincia · /esci termina"
    screen(title, detail)
    while True:
        try:
            prompt = input("tu › ").strip()
        except (EOFError, KeyboardInterrupt):
            break
        if not prompt or prompt == "/esci":
            break
        if prompt == "/nuova":
            history.clear()
            screen(title, detail)
            continue
        chat_turn(title, prompt, detail)
        turn = history + [{"role": "user", "content": prompt}]
        try:
            response = reply(turn)
        except ValueError as err:
            print(err)
            continue
        print(clean(response), flush=True)
        history = turn + [{"role": "assistant", "content": response}]


if __name__ == "__main__":
    main()
