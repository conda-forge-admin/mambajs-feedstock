set -euxo pipefail

# Node 24 on macOS intermittently crashes yarn's fetch step ("EBADF: bad file
# descriptor, close", libuv kqueue assertion); Node 26 is unaffected. Packages
# fetched before the crash stay in the yarn cache, so a retry resumes.
for attempt in 1 2 3; do
  if yarn install --immutable; then break; fi
  if [[ $attempt == 3 ]]; then exit 1; fi
  echo "yarn install failed (attempt $attempt), retrying..." >&2
done
# Build the workspaces with yarn itself, in dependency order, instead of
# `yarn run build` (lerna/nx): nx skips files ignored by the feedstock's
# .gitignore, and the work dir lives under build_artifacts/, so lerna finds
# no packages to build.
yarn workspaces foreach --all --topological run build

# The CLI build already emits a self-contained node bundle.
mkdir -p $PREFIX/lib/mambajs $PREFIX/bin
cp packages/mambajs-cli/dist/index.js $PREFIX/lib/mambajs/mambajs.js
cp $RECIPE_DIR/mambajs $PREFIX/bin/mambajs
chmod +x $PREFIX/bin/mambajs
