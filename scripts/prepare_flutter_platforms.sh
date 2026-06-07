#!/usr/bin/env bash

set -euo pipefail

if ! command -v flutter >/dev/null 2>&1; then
  echo 'Flutter SDK غير مثبت أو غير موجود في PATH.'
  echo 'ثبّت Flutter أولًا ثم أعد تشغيل هذا السكربت.'
  exit 1
fi

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="$(mktemp -d)"

cleanup() {
  rm -rf "${BACKUP_DIR}"
}

trap cleanup EXIT

copy_if_exists() {
  local path="$1"

  if [[ -e "${PROJECT_DIR}/${path}" ]]; then
    mkdir -p "${BACKUP_DIR}/$(dirname "${path}")"
    cp -R "${PROJECT_DIR}/${path}" "${BACKUP_DIR}/${path}"
  fi
}

restore_if_exists() {
  local path="$1"

  if [[ -e "${BACKUP_DIR}/${path}" ]]; then
    rm -rf "${PROJECT_DIR:?}/${path}"
    mkdir -p "${PROJECT_DIR}/$(dirname "${path}")"
    cp -R "${BACKUP_DIR}/${path}" "${PROJECT_DIR}/${path}"
  fi
}

copy_if_exists '.gitignore'
copy_if_exists 'README.md'
copy_if_exists 'analysis_options.yaml'
copy_if_exists 'pubspec.yaml'
copy_if_exists 'lib'
copy_if_exists 'test'

flutter create \
  --platforms=android,ios \
  --project-name news_application \
  --org com.talal.newsapplication \
  "${PROJECT_DIR}"

restore_if_exists '.gitignore'
restore_if_exists 'README.md'
restore_if_exists 'analysis_options.yaml'
restore_if_exists 'pubspec.yaml'
restore_if_exists 'lib'
restore_if_exists 'test'

echo 'تم توليد ملفات iOS وAndroid بنجاح.'
echo 'الخطوة التالية: flutter pub get'

