# Use Amazon Linux 2023 as base image
FROM public.ecr.aws/amazonlinux/amazonlinux:2023

# Update system and install Node.js 20
RUN dnf update -y && \
    dnf install -y nodejs npm && \
    dnf clean all

# Create non-root user
RUN dnf install -y shadow-utils && \
    groupadd -r appuser && useradd -r -g appuser appuser && \
    dnf clean all

# Set working directory
WORKDIR /app

# Copy application files
COPY --chown=appuser:appuser index.js .

# Switch to non-root user
USER appuser

# Expose port 3000
EXPOSE 3000

# Start the application
CMD ["node", "index.js"]
