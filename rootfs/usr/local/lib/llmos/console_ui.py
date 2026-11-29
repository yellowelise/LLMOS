"""Schermate della console LLMOS, anche nei runtime Python dei motori."""
import os
import shutil
import sys


def interactive():
    return sys.stdin.isatty() and sys.stdout.isatty() and os.environ.get("TERM", "") not in ("", "dumb")


def clean(value):
    return "".join(c for c in str(value) if c.isprintable() or c in "\n\t")


def heading(title):
    name = "LLMOS"
    if interactive() and "NO_COLOR" not in os.environ:
        name = "\033[1;96mLLMOS\033[0m"
    return f"{name}  /  {clean(title)}"


def screen(title, detail=""):
    if interactive():
        print("\033[2J\033[H", end="")
    print(heading(title))
    if detail:
        print(clean(detail))
    if interactive():
        print("─" * min(64, max(1, shutil.get_terminal_size().columns - 1)))


def pause():
    if interactive():
        input("\nInvio per continuare › ")


def notice(message):
    print(clean(message), flush=True)
    pause()


def chat_turn(title, prompt, detail):
    if interactive():
        screen(title, detail)
        print(f"Tu\n{clean(prompt)}\n")
    print("Assistente", flush=True)
