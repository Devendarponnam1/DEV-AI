FROM python:3.11-slim
WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 DEVAI_DATA_DIR=/app/data
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY backend backend
COPY frontend frontend
COPY research_assets research_assets
ARG INSTALL_RESEARCH_AI=false
RUN if [ "$INSTALL_RESEARCH_AI" = "true" ]; then pip install --no-cache-dir torch==2.10.0 --index-url https://download.pytorch.org/whl/cpu; fi
EXPOSE 8000
CMD ["python","-m","uvicorn","backend.main:app","--host","0.0.0.0","--port","8000"]
