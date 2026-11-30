"""Catalogo pubblico Hugging Face per la console testuale di LLMOS."""
import json
import re
import urllib.error
import urllib.parse
import urllib.request
from console_ui import notice
from dataclasses import dataclass
from pathlib import PurePosixPath


BASE = "https://huggingface.co"
MODELS = BASE + "/api/models"
PAGE = 7
REPO = re.compile(r"[\w.-]+(?:/[\w.-]+)?", re.ASCII)
QUANTS = ("Q4_K_M", "Q5_K_M", "Q6_K", "Q8_0", "Q3_K_M", "IQ2_M", "F16", "BF16")


def request(url):
    try:
        with urllib.request.urlopen(url, timeout=20) as reply:
            data = json.load(reply)
            link = reply.headers.get("Link", "")
    except (OSError, ValueError) as err:
        code = getattr(err, "code", "")
        raise ValueError(f"Catalogo Hugging Face non disponibile {code}. Verifica la rete e riprova.") from err
    next_page = re.search(r'<([^>]+)>;\s*rel="next"', link)
    url = next_page.group(1) if next_page else ""
    return data, url if url.startswith(MODELS + "?") else ""


@dataclass(frozen=True)
class Weight:
    repo: str
    revision: str
    filename: str
    nbytes: int
    sha256: str

    @property
    def url(self):
        return f"{BASE}/{self.repo}/resolve/{self.revision}/{urllib.parse.quote(self.filename)}"

    @property
    def cache_name(self):
        return PurePosixPath(self.repo, self.revision, self.filename)


def is_model_gguf(filename):
    name = filename.lower()
    return name.endswith(".gguf") and "mmproj" not in name and not re.search(r"-\d+-of-\d+\.gguf$", name)


def gguf_weights(repo, info, quant, max_gb):
    revision = info["sha"]
    if not re.fullmatch(r"[a-f0-9]{40}", revision):
        raise ValueError("Revisione del modello non valida.")
    weights = []
    for item in info.get("siblings", []):
        name = item["rfilename"]
        base = PurePosixPath(name).name.lower()
        if (not is_model_gguf(base) or not name.isprintable() or "\\" in name
                or any(s in ("", ".", "..") for s in name.split("/"))):
            continue
        if quant and not re.search(r"(?:^|[^a-z0-9])" + quant.lower() + r"(?:[^a-z0-9]|$)", base):
            continue
        digest = item.get("lfs", {}).get("sha256", "")
        size = item.get("size", 0)
        if size > 0 and (not max_gb or size <= max_gb * 10**9) and re.fullmatch(r"[a-f0-9]{64}", digest):
            weights.append(Weight(repo, revision, name, size, digest))
    return sorted(weights, key=lambda w: (w.nbytes, w.filename))


def pick_item(title, items, label, choose):
    page = 0
    while items:
        start = page * PAGE
        visible = items[start:start + PAGE]
        actions = []
        if start + PAGE < len(items):
            actions.append("Pagina successiva")
        if page:
            actions.append("Pagina precedente")
        index = choose(f"{title} · pagina {page + 1}", [label(item) for item in visible] + actions)
        if index is None:
            return None
        if index < len(visible):
            return visible[index]
        page += 1 if actions[index - len(visible)] == "Pagina successiva" else -1
    return None


def search_url(engine, filters):
    tags = {"gguf": ["gguf"], "exllamav3": ["exl3"]}.get(engine, ["transformers", "conversational"])
    tags = tags + ([filters["language"]] if filters["language"] else [])
    query = {"filter": tags, "limit": PAGE, "sort": filters["sort"], "direction": -1, "gated": "false",
             "expand": ["gguf" if engine == "gguf" else "safetensors", "downloads"]}
    if engine != "exllamav3":
        query["pipeline_tag"] = "text-generation"
    if filters["search"]:
        query["search"] = filters["search"]
    if filters["size"]:
        query["num_parameters"] = "max:" + filters["size"]
    return MODELS + "?" + urllib.parse.urlencode(query, doseq=True)


def model_label(item):
    count = (item.get("gguf") or item.get("safetensors") or {}).get("total")
    size = f" · {count / 1e9:.2f}B" if count else ""
    return f"{item['id']}{size} · {item.get('downloads', 0):,} download"


def select_variant(engine, repo, filters, choose, weight_label=None):
    if engine == "exllamav3":
        refs, _ = request(f"{MODELS}/{repo}/refs")
        branches = sorted(refs.get("branches", []), key=lambda b: b["name"])
        while True:
            branch = pick_item("Variante EXL3", branches, lambda b: b["name"], choose)
            if not branch:
                return None
            revision = branch["targetCommit"]
            if not re.fullmatch(r"[a-f0-9]{40}", revision):
                raise ValueError("Revisione EXL3 non valida.")
            info, _ = request(f"{MODELS}/{repo}/revision/{revision}")
            files = [s["rfilename"] for s in info.get("siblings", [])]
            if "config.json" in files and any(f.endswith(".safetensors") and "/" not in f for f in files):
                config, _ = request(f"{BASE}/{repo}/raw/{revision}/config.json")
                if (config.get("quantization_config") or {}).get("quant_method") == "exl3":
                    return repo, revision, None
            notice("Questa variante non contiene un checkpoint EXL3 nella radice. Scegli un altro ramo.")
    if engine == "gguf":
        info, _ = request(f"{MODELS}/{repo}?blobs=true")
        weights = gguf_weights(repo, info, filters["quant"], filters["max_gb"])
        if not weights:
            notice("Nessun GGUF a file singolo con questi filtri. Cambia modello o quantizzazione.")
            return None
        weight = pick_item("File GGUF · dal più piccolo", weights,
                           weight_label or (lambda w: f"{w.filename} · {w.nbytes / 1e9:.2f} GB"), choose)
        return (repo, info["sha"], weight) if weight else None
    info, _ = request(f"{MODELS}/{repo}?blobs=true")
    files = {item["rfilename"]: item.get("size", 0) for item in info.get("siblings", [])}
    weights = [size for name, size in files.items() if re.fullmatch(r"model(?:-\d+-of-\d+)?\.safetensors", name)]
    if engine == "unsloth" and {"adapter_config.json", "adapter_model.safetensors"} <= files.keys():
        print(f"{repo} · adattatore LoRA, richiede anche i pesi del modello base.")
        return repo, info["sha"], None
    if "config.json" not in files or not weights:
        notice("Nessun checkpoint Transformers standard in safetensors. Scegli un altro modello.")
        return None
    print(f"{repo} · pesi {sum(weights) / 1e9:.2f} GB")
    return repo, info["sha"] if engine == "unsloth" else "main", None


def results(engine, filters, choose, weight_label=None):
    urls = [search_url(engine, filters)]
    pages = []
    page = 0
    while True:
        if page == len(pages):
            print("Ricerca su Hugging Face…", flush=True)
            rows, more = request(urls[page])
            rows = [r for r in rows if REPO.fullmatch(r["id"]) and ".." not in r["id"]
                    and all(part not in (".", "-") for part in r["id"].split("/"))]
            pages.append(rows)
            if more:
                urls.append(more)
        rows = pages[page]
        actions = []
        if page + 1 < len(urls):
            actions.append("Pagina successiva")
        if page:
            actions.append("Pagina precedente")
        actions.append("Modifica filtri")
        title = f"Modelli Hugging Face · pagina {page + 1}"
        if not rows:
            title += " · Nessun modello in questa pagina"
        index = choose(title, [model_label(r) for r in rows] + actions)
        if index is None:
            return None
        if index < len(rows):
            selection = select_variant(engine, rows[index]["id"], filters, choose, weight_label)
            if selection:
                return selection
            continue
        action = actions[index - len(rows)]
        if action == "Modifica filtri":
            return None
        page += 1 if action == "Pagina successiva" else -1


def browse(engine, choose, *, weight_label=None):
    filters = dict(search="", size="", language="", sort="downloads", quant="", max_gb=0)
    options = {
        "size": [("Qualsiasi", "")] + [(f"Fino a {n}B", f"{n}B") for n in (1, 3, 8, 14, 32, 70)],
        "language": [("Tutte", ""), ("Italiano", "it"), ("Inglese", "en"), ("Francese", "fr"),
                     ("Tedesco", "de"), ("Spagnolo", "es")],
        "sort": [("Più scaricati", "downloads"), ("Più apprezzati", "likes"), ("Aggiornati di recente", "lastModified")],
        "quant": [("Tutte", "")] + [(q, q) for q in QUANTS],
        "max_gb": [("Qualsiasi", 0)] + [(f"Fino a {n} GB", n) for n in (1, 2, 4, 8, 16, 32, 64)],
    }
    titles = {"size": "Numero di parametri", "language": "Lingua dichiarata", "sort": "Ordine",
              "quant": "Quantizzazione dei file", "max_gb": "Dimensione del file"}
    keys = ["size", "language", "sort"] + (["quant", "max_gb"] if engine == "gguf" else [])
    while True:
        entries = ["Mostra risultati", "Famiglia o parola chiave · " + (filters["search"] or "tutte")]
        for key in keys:
            value = next(label for label, val in options[key] if val == filters[key])
            entries.append(f"{titles[key]} · {value}")
        index = choose("Catalogo pubblico Hugging Face", entries)
        if index is None:
            return None
        if index == 0:
            try:
                selection = results(engine, filters, choose, weight_label)
            except ValueError as err:
                notice(err)
                continue
            if selection:
                return selection
        elif index == 1:
            families = ["Tutte", "Qwen", "Llama", "Gemma", "Mistral", "Phi", "SmolLM", "LFM", "Altro nome…"]
            i = choose("Famiglia o nome parziale", families)
            if i is not None:
                if families[i] == "Altro nome…":
                    filters["search"] = input("Nome parziale › ").strip()
                else:
                    filters["search"] = families[i] if i else ""
        else:
            key = keys[index - 2]
            i = choose(titles[key], [label for label, _ in options[key]])
            if i is not None:
                filters[key] = options[key][i][1]
