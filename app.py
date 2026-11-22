import streamlit as st
import pandas as pd
import joblib
import numpy as np

# 1. تحميل الموديل والـ Encoder والـ Features اللي حفظناهم
@st.cache_resource # عشان التطبيق ميعملش لود للموديل كل مرة
def load_models():
    model = joblib.load('insulin_model.pkl')
    le = joblib.load('insulin_label_encoder.pkl')
    features = joblib.load('insulin_features.pkl')
    return model, le, features

model, le, features = load_models()

# 2. تصميم الواجهة (UI)
st.set_page_config(page_title="Diabetes Patient Support", page_icon="🩺", layout="wide")

st.markdown("""
    <h1 style='text-align: center; color: #2E86C1;'>🩺 Patient Insulin Dosage Support</h1>
    <p style='text-align: center;'>Enter your health metrics below to get a personalized recommendation for your insulin dosage.</p>
    <hr>
""", unsafe_allow_html=True)

# تقسيم الشاشة لعمودين عشان تبقى شكلها احترافي
col1, col2 = st.columns(2)

with col1:
    st.subheader("👤 Personal Information")
    age = st.number_input("Age (years)", min_value=1, max_value=100, value=45)
    gender = st.selectbox("Gender", ["male", "female"])
    family_history = st.selectbox("Family History of Diabetes", ["yes", "no"])
    weight = st.number_input("Weight (kg)", min_value=30.0, max_value=200.0, value=70.0)
    bmi = st.number_input("BMI", min_value=10.0, max_value=50.0, value=25.0)

with col2:
    st.subheader("🩸 Clinical Measurements")
    glucose_level = st.number_input("Glucose Level (mg/dL)", min_value=50.0, max_value=400.0, value=150.0)
    hba1c = st.number_input("HbA1c (%)", min_value=3.0, max_value=15.0, value=7.0)
    creatinine = st.number_input("Creatinine (mg/dL)", min_value=0.1, max_value=5.0, value=1.0)
    insulin_sensitivity = st.number_input("Insulin Sensitivity", min_value=0.1, max_value=5.0, value=1.0)

st.subheader("🏃 Lifestyle & Medications")
col3, col4 = st.columns(2)
with col3:
    physical_activity = st.slider("Physical Activity (hours/week)", 0.0, 20.0, 5.0)
    sleep_hours = st.slider("Sleep Hours per night", 0.0, 12.0, 7.0)
with col4:
    food_intake = st.selectbox("Food Intake Level", ["low", "medium", "high"])
    previous_medications = st.selectbox("Previous Medications", ["none", "oral", "insulin", "both"])

st.markdown("<br>", unsafe_allow_html=True)

# 3. زرار التوقع
if st.button("💉 Predict Insulin Dosage", use_container_width=True):
    
    # تجهيز الداتا بنفس شكل اللي الموديل اتدرب عليه
    input_data = pd.DataFrame({
        'age': [age], 
        'gender': [gender], 
        'family_history': [family_history],
        'glucose_level': [glucose_level], 
        'physical_activity': [physical_activity],
        'food_intake': [food_intake], 
        'previous_medications': [previous_medications],
        'BMI': [bmi], 
        'HbA1c': [hba1c], 
        'weight': [weight],
        'insulin_sensitivity': [insulin_sensitivity], 
        'sleep_hours': [sleep_hours],
        'creatinine': [creatinine]
    })
    
    # التحويل لـ Dummies
    input_encoded = pd.get_dummies(input_data, drop_first=True)
    
    # إعادة ترتيب الأعمدة عشان تطابق تدريب الموديل بالظبط
    input_encoded = input_encoded.reindex(columns=features, fill_value=0)
    
    # عمل التوقع
    prediction = model.predict(input_encoded)[0]
    predicted_label = le.inverse_transform([prediction])[0]
    
    st.markdown("---")
    st.subheader("📊 Prediction Result")
    
    # عرض النتيجة بشكل جذاب
    if predicted_label == 'up':
        st.error(f"### Action Required: INCREASE Insulin Dosage (UP)")
        st.warning("⚠️ Your metrics indicate a need for a higher insulin dose. Please consult your doctor before making major changes.")
    elif predicted_label == 'down':
        st.info(f"### Action Required: DECREASE Insulin Dosage (DOWN)")
        st.warning("⚠️ Your insulin dose should be lowered. Monitor your glucose closely to avoid hypoglycemia.")
    else:
        st.success(f"### Action Required: KEEP DOSAGE STEADY")
        st.balloons()
        st.success("✅ Great job! Your current insulin dosage is optimal. Maintain your healthy habits.")