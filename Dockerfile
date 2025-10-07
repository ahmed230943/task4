# Use an official nginx image
FROM nginx:alpine

# Copy static website into nginx directory
COPY index.html /usr/share/nginx/html/

# Expose port 80
EXPOSE 80
