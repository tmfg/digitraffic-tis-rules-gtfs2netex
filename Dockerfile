FROM node:24.24.0-alpine3.24@sha256:0a86784c21bbebb1d901d01fcfb06659da580c0d7e81a712d93e4fa2fb3a89f0 AS build

WORKDIR /usr/src/app

COPY package*.json ./
COPY tsconfig.json ./
RUN npm ci

COPY ./src/ ./src/
RUN npm run build
RUN npm prune --omit=dev

FROM node:24.24.0-alpine3.24@sha256:0a86784c21bbebb1d901d01fcfb06659da580c0d7e81a712d93e4fa2fb3a89f0
WORKDIR /usr/src/app
# copy built files and dependencies
COPY --from=build /usr/src/app/node_modules ./node_modules
COPY --from=build /usr/src/app/build ./build
# copy package info for npm
COPY package*.json ./
# copy NeTEx schema files
COPY ./src/netex/xsd/ ./src/netex/xsd/

CMD npm run convert -- --gtfs /inputs/gtfs.zip --netex /outputs
