#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_VERSION="${LUNA_APP_VERSION:-$(awk -F '[ +]' '/^version: / { print $2 }' "${ROOT_DIR}/apps/flutter_app/pubspec.yaml")}"
APK_OUT="${ROOT_DIR}/dist/LunaTavern-v${APP_VERSION}-release.apk"
ANDROID_SDK="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-/opt/android-sdk}}"
BUILD_TOOLS_DIR="${ANDROID_SDK}/build-tools/35.0.0"

WITH_NDK=false
SKIP_APK=false

for arg in "$@"; do
  case "$arg" in
    --with-ndk) WITH_NDK=true ;;
    --skip-apk) SKIP_APK=true ;;
    -h|--help)
      cat <<'EOF'
Usage: ./scripts/build-all.sh [--with-ndk] [--skip-apk]

Options:
  --with-ndk   Cross-compile Android arm64-v8a & armeabi-v7a libluna_core.so via cargo-ndk
  --skip-apk   Run all tests and desktop checks without building the Android Release APK
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

echo "==> [1/6] Running Rust workspace tests (crates/luna-core & crates/luna-ffi)"
cargo test --manifest-path "${ROOT_DIR}/crates/Cargo.toml"
cargo build --manifest-path "${ROOT_DIR}/crates/Cargo.toml" -p luna-ffi --release

if [[ "$WITH_NDK" == "true" ]]; then
  echo "==> [1b/6] Cross-compiling Android JNI libluna_core.so"
  (
    cd "${ROOT_DIR}/crates"
    RUSTFLAGS="-C link-arg=-Wl,-z,max-page-size=16384" cargo ndk \
      -t arm64-v8a -t armeabi-v7a -t x86_64 --platform 24 \
      -o luna-ffi/dist/jniLibs build -p luna-ffi --release
  )
fi

if [[ -d "${ROOT_DIR}/crates/luna-ffi/dist/jniLibs" ]]; then
  echo "==> [2/6] Syncing prebuilt Rust JNI libraries into Flutter Android jniLibs"
  mkdir -p "${ROOT_DIR}/apps/flutter_app/android/app/src/main/jniLibs"
  cp -a "${ROOT_DIR}/crates/luna-ffi/dist/jniLibs/." "${ROOT_DIR}/apps/flutter_app/android/app/src/main/jniLibs/"
fi

echo "==> [3/6] Testing and building @lunatavern/core (pnpm)"
pnpm --dir "${ROOT_DIR}" --filter @lunatavern/core test
pnpm --dir "${ROOT_DIR}" --filter @lunatavern/core build

echo "==> [4/6] Building Tauri v2 Desktop frontend & checking Rust backend"
pnpm --dir "${ROOT_DIR}" --filter @lunatavern/desktop build
cargo check --manifest-path "${ROOT_DIR}/apps/desktop/src-tauri/Cargo.toml"

echo "==> [5/6] Running Flutter analyze & tests"
(
  cd "${ROOT_DIR}/apps/flutter_app"
  flutter analyze
  flutter test
)

if [[ "$SKIP_APK" == "true" ]]; then
  echo "==> Done (--skip-apk enabled)."
  exit 0
fi

echo "==> [6/6] Building and verifying signed Android Release APK"
(
  cd "${ROOT_DIR}/apps/flutter_app"
  flutter build apk --release
)

mkdir -p "${ROOT_DIR}/dist"
cp "${ROOT_DIR}/apps/flutter_app/build/app/outputs/flutter-apk/app-release.apk" "${APK_OUT}"

if [[ -x "${BUILD_TOOLS_DIR}/apksigner" ]]; then
  "${BUILD_TOOLS_DIR}/apksigner" verify --verbose "${APK_OUT}"
fi
if [[ -x "${BUILD_TOOLS_DIR}/aapt2" ]]; then
  "${BUILD_TOOLS_DIR}/aapt2" dump badging "${APK_OUT}" | head -n 20
fi

ls -lh "${APK_OUT}"
echo "==> Build & verification completed successfully: ${APK_OUT}"
