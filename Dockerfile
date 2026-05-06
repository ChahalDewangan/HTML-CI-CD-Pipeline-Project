# ─────────────────────────────────────────────────────────
# Dockerfile
# Serves the static HTML app using Nginx on port 80
# ─────────────────────────────────────────────────────────

# Use official lightweight Nginx image as base
FROM nginx:alpine

# Set a label for your Docker image (update with your name)
LABEL maintainer="yourname@email.com"
LABEL project="html-cicd-pipeline"

# Remove default Nginx welcome page
RUN rm -rf /usr/share/nginx/html/*

# Copy our HTML application files into the Nginx web root
COPY index.html /usr/share/nginx/html/index.html

# Expose port 80 for HTTP traffic
EXPOSE 80

# Start Nginx in the foreground (required for Docker containers)
CMD ["nginx", "-g", "daemon off;"]
