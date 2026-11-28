"""Production WSGI entry point; load TensorFlow and the model once per process."""

from server_py import app, load_model_and_labels

load_model_and_labels()
