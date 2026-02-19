import cv2
import numpy as np
import os
import joblib  # Import joblib untuk memuat model
from flask import Flask, request, jsonify
from sklearn.svm import SVC
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, confusion_matrix, accuracy_score
from skimage.feature import graycomatrix, graycoprops
from werkzeug.utils import secure_filename

app = Flask(__name__)

# Muat model SVM yang sudah disimpan
# data = joblib.load('svm_model224.pkl')
data = joblib.load('svm_model100.pkl')
# data = joblib.load('svm_model200.pkl')
# data = joblib.load('svm_model300.pkl')
model = data['model']
model_accuracy = data['accuracy']

# Parameter GLCM
distances = [1]
angles = [0, np.pi/4, np.pi/2, 3*np.pi/4]

# Fungsi ekstraksi fitur GLCM
def extract_glcm_features(image):
    glcm = graycomatrix(image, distances, angles, 256, symmetric=True, normed=True)
    contrast = graycoprops(glcm, 'contrast').mean()
    dissimilarity = graycoprops(glcm, 'dissimilarity').mean()
    energy = graycoprops(glcm, 'energy').mean()
    correlation = graycoprops(glcm, 'correlation').mean()
    # Hitung entropy manual
    entropy = -np.sum(glcm * np.log2(glcm + (glcm == 0)))
    return [contrast, dissimilarity, entropy, energy, correlation]

# Fungsi untuk memproses gambar dan melakukan prediksi
def predict_image(image_path):
    img = cv2.imread(image_path)
    if img is None:
        return None
    # resized = cv2.resize(img, (224, 224))
    resized = cv2.resize(img, (100, 100))
    # resized = cv2.resize(img, (200, 200))
    # resized = cv2.resize(img, (300, 300))
    gray = cv2.cvtColor(resized, cv2.COLOR_BGR2GRAY)
    features = extract_glcm_features(gray)
    prediction = model.predict([features])
    return prediction[0]

@app.route('/predict', methods=['POST'])
def predict():
    if 'file' not in request.files:
        return jsonify({'error': 'No file part'})

    file = request.files['file']
    if file.filename == '':
        return jsonify({'error': 'No selected file'})

    os.makedirs('uploads', exist_ok=True)
    filename = secure_filename(file.filename)
    filepath = os.path.join('uploads', filename)
    file.save(filepath)

    try:
        prediction = predict_image(filepath)
        os.remove(filepath)

        if prediction:
            return jsonify({
                'kelas': str(prediction),
                # 'akurasi_model': f"{model_accuracy * 100:.2f}%"
            })
        else:
            return jsonify({'error': 'Error in image processing'})
    except Exception as e:
        return jsonify({'error': f'Server error: {str(e)}'})

    # if 'file' not in request.files:
    #     return jsonify({'error': 'No file part'})

    # file = request.files['file']
    # if file.filename == '':
    #     return jsonify({'error': 'No selected file'})

    # # Menyimpan file yang diupload
    # filename = secure_filename(file.filename)
    # filepath = os.path.join('uploads', filename)
    # file.save(filepath)

    # # Prediksi kelas dari gambar yang diupload
    # prediction = predict_image(filepath)

    # if prediction:
    #     return jsonify({'kelas': prediction})
    # else:
    #     return jsonify({'error': 'Error in image processing'})

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
