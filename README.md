# Flask Plant Disease Prediction API

## Deploy to Northflank

The repository is set up to build a Docker image with Gunicorn and the model
downloaded from Hugging Face during the image build.

1. In Northflank, create a project and connect the GitHub account that owns
   `Ahmad-dizo/cropix`.
2. Create a **Combined** service using repository `cropix`, branch `main`, and
   build type **Dockerfile**. Set Dockerfile path to `/Dockerfile` and build
   context to `/`.
3. Expose container port `5000` as public HTTP. The container listens on this
   port and serves both the website and its API.
4. Set `KERAS_BACKEND=tensorflow` and `MODEL_INPUT_MODE=raw`. Add
   `OPENAI_API_KEY` as a secret only if you want AI chat/advice.
5. Choose at least 2 GB RAM and one CPU for the model. Use the `/health` path
   for the service health check. When deployment is ready, `/health` returns
   `model_loaded: true`.

The public Hugging Face model is downloaded during the Docker build, so no
`HF_TOKEN` or runtime `HF_MODEL_URL` is required. Northflank's free Sandbox
includes up to $20/month of resource usage; the 1 CPU / 2 GB plan can exceed
that amount if it runs all month, so check the resource estimate before leaving
the service running continuously.

## Deploy to Render

This repository is configured for a Docker web service through `render.yaml`.
The Keras model is downloaded from Hugging Face during the Docker build, so it
does not need to be committed to GitHub.

1. Push these files to your GitHub repository.
2. In Render, select **New +** > **Blueprint**, connect the GitHub repository,
   and approve the detected `croppix-api` service.
3. Set any secrets in Render's Environment tab (for example `OPENAI_API_KEY`,
   `EMAIL_PASSWORD`, and `CONTACT_RECEIVER`). Do not commit them to GitHub.
4. Deploy, then open `https://YOUR-SERVICE.onrender.com/health`. It should
   return `"status":"ok"` after the model has loaded.

The main Render URL (`https://YOUR-SERVICE.onrender.com/`) serves the CROPIX
website as well as the API, so no frontend API URL change is required.

If you need a different model later, update `MODEL_URL` in the `Dockerfile`
and redeploy. The Blueprint starts on Render's free plan for testing. TensorFlow
can be memory-intensive, so switch to a plan with at least 2 GB RAM only if the
free service runs out of memory.

## Deploy to Enzonic Python hosting

Use Enzonic's **Python hosting server** for this model-backed app. Enzonic
Deploy detects Flask as serverless functions; this app loads TensorFlow and the
model when `server_py.py` runs as a persistent process.

1. Create a Python server from this GitHub repository (not an Enzonic Deploy
   Flask project) and select Python 3.12.
2. Set the startup command to `python -u server_py.py`.
3. Add `HF_MODEL_URL` with the Hugging Face `resolve/main` URL for
   `plant_disease_model.keras`.
4. Add `KERAS_BACKEND=tensorflow` and `MODEL_INPUT_MODE=raw`. Add
   `OPENAI_API_KEY` only if you want the AI chat/advice features.
5. Use a server plan with more than 512 MB RAM; 2 GB is a safer starting point
   for TensorFlow and the model. After startup, `/health` should return
   `model_loaded: true`.

The project uses `tensorflow-cpu` and Pillow for image annotation to avoid
installing the larger GPU-enabled TensorFlow package and OpenCV.

This project exposes a simple Flask API that loads a Keras model and provides an endpoint to predict an uploaded image.

Files:
- `server_py.py` - Flask app with `/predict` endpoint (and existing `/api/chat` proxy)
- `plant_disease_model.keras` - your trained Keras model (already in the repo)
- `labels.txt` (optional) - one label per line matching model output order
- `predict_example_frontend.html` - minimal frontend example using `fetch()`
- `requirements.txt` - Python dependencies

Run locally (create a virtualenv first):

```bash
python -m venv .venv
.\.venv\Scripts\activate    # Windows
pip install -r requirements.txt
python server_py.py
```

The server will start on port 5000. The `/predict` endpoint accepts a `multipart/form-data` POST with field name `image`.

Example `curl` call:

```bash
curl -X POST -F "image=@/path/to/photo.jpg" http://localhost:5000/predict
```

Open `predict_example_frontend.html` in your browser (or serve it) and use the form to send images to the API.

Notes:
- If `labels.txt` exists beside `server_py.py`, it will be used to map predicted indices to human-friendly labels.
- The code attempts to handle both binary (single-output) and multi-class model outputs.
- For production, consider using a WSGI server (gunicorn/uvicorn) and secure CORS origins.
