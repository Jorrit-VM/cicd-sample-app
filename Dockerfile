# Image voor de Flask sample-app (labo 1, geautomatiseerd in labo 2)
FROM python:3.13-slim

# Flask installeren (--no-cache-dir houdt het image kleiner)
RUN pip install --no-cache-dir flask

# Werkmap in de container
WORKDIR /home/myapp

# De app-bestanden kopiëren
COPY static ./static/
COPY templates ./templates/
COPY sample_app.py .

# De app luistert op poort 5050
EXPOSE 5050

CMD ["python", "sample_app.py"]