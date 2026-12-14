"""Applies the HW2 Android setup after `flutter create`.

Usage: python tool/configure_android.py   (run from the project root)

- Sets the application id and app label required by the assignment.
- Prepares fingerprint sign-in (local_auth): FlutterFragmentActivity,
  USE_BIOMETRIC permission and AppCompat launch themes.

Safe to run more than once. Gradle file names differ between Flutter versions
(build.gradle vs build.gradle.kts), so every step patches whichever exists.
"""
import pathlib
import re

STUDENT_ID = "402111585"
# Android requires every package segment to start with a letter, so the
# required `ir.sharif.mp.<std_id>` cannot be installed as-is.
APPLICATION_ID = f"ir.sharif.mp.s{STUDENT_ID}"

ANDROID = pathlib.Path("android/app")
MAIN = ANDROID / "src/main"


def patch(path: pathlib.Path, patterns: list[tuple[str, str]]) -> None:
    text = path.read_text(encoding="utf-8")
    original = text
    for pattern, replacement in patterns:
        text = re.sub(pattern, replacement, text)
    if text != original:
        path.write_text(text, encoding="utf-8")
        print(f"patched {path}")
    else:
        print(f"unchanged {path}")


def set_identity() -> None:
    for name in ("build.gradle.kts", "build.gradle"):
        gradle = ANDROID / name
        if gradle.exists():
            patch(gradle, [
                (r'applicationId\s*=?\s*"[^"]*"', f'applicationId = "{APPLICATION_ID}"'),
            ])
    patch(MAIN / "AndroidManifest.xml", [
        (r'android:label="[^"]*"', f'android:label="{STUDENT_ID}"'),
    ])


def prepare_biometrics() -> None:
    # local_auth needs a FragmentActivity.
    for activity in MAIN.rglob("MainActivity.*"):
        patch(activity, [
            (r"io\.flutter\.embedding\.android\.FlutterActivity\b",
             "io.flutter.embedding.android.FlutterFragmentActivity"),
            (r":\s*FlutterActivity\(\)", ": FlutterFragmentActivity()"),
            (r"extends\s+FlutterActivity\b", "extends FlutterFragmentActivity"),
        ])

    manifest = MAIN / "AndroidManifest.xml"
    text = manifest.read_text(encoding="utf-8")
    if "USE_BIOMETRIC" not in text:
        text = text.replace(
            "<application",
            '<uses-permission android:name="android.permission.USE_BIOMETRIC"/>\n    <application',
            1,
        )
        manifest.write_text(text, encoding="utf-8")
        print(f"patched {manifest}")

    # The biometric dialog needs AppCompat launch/normal themes.
    for styles in MAIN.glob("res/values*/styles.xml"):
        patch(styles, [
            (r"@android:style/Theme\.Light\.NoTitleBar", "Theme.AppCompat.Light.NoActionBar"),
            (r"@android:style/Theme\.Black\.NoTitleBar", "Theme.AppCompat.NoActionBar"),
        ])


def main() -> None:
    set_identity()
    prepare_biometrics()
    print("Done. Run `flutter clean` and `flutter pub get` before building.")


if __name__ == "__main__":
    main()
