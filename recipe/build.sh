set -euxo pipefail


# yarn 3 on Node >= 24 intermittently fails the fetch step with
# "EBADF: bad file descriptor, close" (seen on osx). Packages fetched before
# the failure stay in the yarn cache, so retrying is cheap and usually enough.
for attempt in 1 2 3; do
  if yarn install --frozen-lockfile; then
    break
  fi
  if [[ $attempt == 3 ]]; then
    echo "yarn install failed after $attempt attempts" >&2
    exit 1
  fi
  echo "yarn install failed (attempt $attempt), retrying..." >&2
done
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
