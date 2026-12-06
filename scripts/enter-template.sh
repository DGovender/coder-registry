#!/usr/bin/env bash

selector="${1:?Expected a template name}"
namespace=
template="$selector"
if [[ $selector == */* ]]; then
  namespace="${selector%%/*}"
  template="${selector#*/}"
  if [[ $namespace != darieng && $namespace != mip ]]; then
    printf 'Unknown template namespace: %s (expected darieng or mip)\n' "$namespace" >&2
    return 1
  fi
fi

if [[ ! $template =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  printf 'Invalid template name: %s\n' "$template" >&2
  return 1
fi

if [[ -z $namespace ]]; then
  for candidate in darieng mip; do
    [[ -f "$candidate/templates/$template/main.tf" ]] || continue
    if [[ -n $namespace ]]; then
      printf 'Ambiguous template %s: use darieng/%s or mip/%s.\n' "$template" "$template" "$template" >&2
      return 1
    fi
    namespace="$candidate"
  done
  if [[ -z $namespace ]]; then
    printf 'Template not found in darieng or mip: %s\n' "$template" >&2
    return 1
  fi
fi

template_dir="$namespace/templates/$template"
if [[ ! -f "$template_dir/main.tf" ]]; then
  printf 'Template not found: %s\n' "$template_dir" >&2
  return 1
fi

template_org="$namespace"
cd -- "$template_dir"
