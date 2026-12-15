set -euxo pipefail


yarn install --frozen-lockfile
# Build each workspace explicitly instead of `yarn run build` (lerna/nx):
# nx skips files ignored by the feedstock's .gitignore, and the work dir
# lives under build_artifacts/, so lerna finds no packages to build.
yarn workspace @emscripten-forge/mambajs-core run build
yarn workspace @emscripten-forge/mambajs run build
yarn workspace @emscripten-forge/mambajs-cli run build

npx esbuild packages/mambajs-cli/dist/index.js --bundle --platform=node --outfile=mambajs.js

mkdir -p $PREFIX/lib/mambajs

cp mambajs.js $PREFIX/lib/mambajs/mambajs.js
cp $RECIPE_DIR/mambajs $PREFIX/bin/mambajs

chmod +x $PREFIX/bin/mambajs
