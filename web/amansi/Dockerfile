FROM node:22-alpine AS base
ENV PNPM_HOME=/pnpm
ENV PATH=$PNPM_HOME:$PATH
RUN corepack enable

FROM base AS build
WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN --mount=type=cache,id=pnpm,target=/pnpm/store pnpm install --frozen-lockfile
COPY . .
ARG NEXT_PUBLIC_SITE_URL
ARG NEXT_PUBLIC_API_BASE_URL
ARG NEXT_PUBLIC_GOOGLE_MAPS_API_KEY
ARG NEXT_PUBLIC_VENDOR_PANEL_URL
ARG NEXT_PUBLIC_APP_STORE_URL
ARG NEXT_PUBLIC_GOOGLE_PLAY_URL
ARG NEXT_PUBLIC_RIDER_APP_STORE_URL
ARG NEXT_PUBLIC_RIDER_GOOGLE_PLAY_URL
RUN pnpm build

FROM node:22-alpine AS runtime
ENV NODE_ENV=production
ENV HOSTNAME=0.0.0.0
WORKDIR /app
RUN addgroup -S amansi && adduser -S amansi -G amansi
COPY --from=build --chown=amansi:amansi /app/.next/standalone ./
COPY --from=build --chown=amansi:amansi /app/.next/static ./.next/static
COPY --from=build --chown=amansi:amansi /app/public ./public
USER amansi
EXPOSE 3000
CMD ["node", "server.js"]
