set -euxo pipefail

yarn install --immutable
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
