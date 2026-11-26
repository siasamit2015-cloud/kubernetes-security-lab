FROM python:3.12-slim
RUN useradd --uid 1000 --no-create-home --shell /usr/sbin/nologin appuser
WORKDIR /app
COPY server.py .
USER 1000
EXPOSE 8080
CMD ["python3", "server.py"]
