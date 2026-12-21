#!/bin/zsh
set -euo pipefail
ROOT_DIR="${0:A:h:h}"
DOCUMENTS_DIR="${1:?Pass the destination documentation directory}"
mkdir -p "${DOCUMENTS_DIR}"
ditto "${ROOT_DIR}/docs/Friend-Readme.txt" "${DOCUMENTS_DIR}/请先阅读-简体中文.txt"
ditto "${ROOT_DIR}/docs/Friend-Readme.en.txt" "${DOCUMENTS_DIR}/Read-Me-English.txt"
ditto "${ROOT_DIR}/LICENSE" "${DOCUMENTS_DIR}/LICENSE.txt"
ditto "${ROOT_DIR}/docs/License-Summary.zh-CN.txt" "${DOCUMENTS_DIR}/许可说明-简体中文.txt"
