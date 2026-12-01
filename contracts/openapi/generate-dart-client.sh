#!/usr/bin/env sh
# Regenerates the Dart API client (apps/mobile/packages/rise_api) from rise-api.yaml.
# Needs Docker. Run from the repository root:  sh contracts/openapi/generate-dart-client.sh
# CI runs it and fails if the result differs from the committed client.
set -eu
# Git Bash on Windows rewrites /local paths; turn that off.
export MSYS_NO_PATHCONV=1

GENERATOR_IMAGE="openapitools/openapi-generator-cli:v7.14.0"
OUT="apps/mobile/packages/rise_api"
TMP="$OUT.tmp"

# Generate into a temporary folder, so a failed run never leaves a half-written client
rm -rf "$TMP"
docker run --rm -u "$(id -u):$(id -g)" -v "$PWD:/local" "$GENERATOR_IMAGE" generate \
  -i /local/contracts/openapi/rise-api.yaml \
  -g dart \
  -o "/local/$TMP" \
  --additional-properties=pubName=rise_api,pubLibrary=rise_api,pubDescription="Rise API client (generated)",pubAuthor=Rise,pubVersion=0.1.0,hideGenerationTimestamp=true \
  --global-property=apiTests=false,modelTests=false,apiDocs=false,modelDocs=false
rm -rf "$OUT"
mv "$TMP" "$OUT"

# Fit the generated package into the Flutter workspace
rm -rf "$OUT/.travis.yml" "$OUT/git_push.sh" "$OUT/test" "$OUT/doc" "$OUT/.openapi-generator-ignore"
sed -i 's/^environment:.*/environment:/; s/^  sdk:.*/  sdk: ^3.10.0/' "$OUT/pubspec.yaml"
sed -i '/^dev_dependencies:/,/^  test:/d; /^homepage:/d' "$OUT/pubspec.yaml"
grep -q '^resolution: workspace' "$OUT/pubspec.yaml" || printf '\nresolution: workspace\n' >> "$OUT/pubspec.yaml"
cat > "$OUT/analysis_options.yaml" <<'EOF'
# Generated code: analysed, but lints that the generator does not follow are switched off
analyzer:
  errors:
    unused_import: ignore
    unnecessary_import: ignore
    deprecated_member_use: ignore
linter:
  rules: []
EOF
echo "Dart client generated in $OUT"
