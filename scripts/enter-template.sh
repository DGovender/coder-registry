#!/usr/bin/env bash

template="${1:?Expected a template name}"
if [[ ! $template =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  printf 'Invalid template name: %s\n' "$template" >&2
  return 1
fi

if [[ ! -f "$template/main.tf" ]]; then
  printf 'Template not found: %s\n' "$template" >&2
  return 1
fi

cd -- "$template"
