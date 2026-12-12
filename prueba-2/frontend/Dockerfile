#DOC EN REVISION

# Stage 1: Build the React application.
FROM node:22-bookworm-slim AS builder

WORKDIR /app

# Install dependencies using the original lockfile.
COPY package.json package-lock.json ./

RUN npm ci

COPY . .

# Use a relative API URL in the container build without modifying the repository.
RUN sed -i 's|http://localhost:8000/api/|/api/|g' src/config/constant.js

RUN npm run build

# Stage 2: Serve the compiled application using Nginx.
FROM nginx:stable-alpine

# Copy the compiled React application.
COPY --from=builder /app/build /usr/share/nginx/html

# Configure SPA routing and API reverse proxy.
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]