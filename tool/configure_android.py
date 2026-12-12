"""Applies the HW2 Android identity after `flutter create`.

Usage: python tool/configure_android.py

Why a script: the Gradle file format differs between Flutter versions
(build.gradle vs build.gradle.kts), so it patches whichever one exists.
"""
import pathlib
import re

STUDENT_ID = "402111585"
# Android requires every package segment to start with a letter, so the
# required `ir.sharif.mp.<std_id>` cannot be installed as-is.
APPLICATION_ID = f"ir.sharif.mp.s{STUDENT_ID}"

ANDROID = pathlib.Path("android/app")


def patch(path: pathlib.Path, patterns: list[tuple[str, str]]) -> None:
    text = path.read_text(encoding="utf-8")
    for pattern, replacement in patterns:
        text = re.sub(pattern, replacement, text)
    path.write_text(text, encoding="utf-8")
    print(f"patched {path}")


def main() -> None:
    for name in ("build.gradle.kts", "build.gradle"):
        gradle = ANDROID / name
        if gradle.exists():
            patch(gradle, [
                (r'applicationId\s*=?\s*"[^"]*"', f'applicationId = "{APPLICATION_ID}"'),
            ])
    manifest = ANDROID / "src/main/AndroidManifest.xml"
    patch(manifest, [(r'android:label="[^"]*"', f'android:label="{STUDENT_ID}"')])
    print("namespace and MainActivity are left untouched; only applicationId changes.")


if __name__ == "__main__":
    main()
