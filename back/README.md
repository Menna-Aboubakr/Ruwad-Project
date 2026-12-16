# FloraCare — Plant Disease Diagnosis

تطبيق **FloraCare** لتشخيص أمراض أوراق النباتات باستخدام الذكاء الاصطناعي (**EfficientNetB0**)، ويتكون من:
- **Backend (`FastAPI`)**: يستقبل صورة ورقة النبات عبر `/predict` ويشغّل نموذج `plant_disease_efficientnet.keras` لإرجاع التصنيف ونسبة الثقة.
- **Frontend (`Flutter`)**: واجهة تفاعلية لاختيار أو تصوير صورة النبات، عرض حالة التحليل، والاطلاع على نتيجة التشخيص ودليل العلاج.

---

## هيكل المشروع

- **فولدر الباك إند (`back`)**: يحتوي على `main.py` وملف الموديل `plant_disease_efficientnet.keras`.
- **فولدر الفرونت إند (`flutter`)**: مشروع Flutter الخاص بالتطبيق.

> **ملاحظة مهمة:** تأكد من وجود ملف `plant_disease_efficientnet.keras` في نفس فولدر `main.py` قبل تشغيل السيرفر.

---

## أوامر التشغيل والـ URL لكل بيئة

### 1. تشغيل الباك إند (في Terminal داخل فولدر `back`)

- **اللاب / السيرفر المحلي (على نفس الجهاز):**
  - الأمر:
    ```bash
    uvicorn main:app --reload
    ```
  - الـ URL: `http://127.0.0.1:8000/predict` *(وصفحة الـ API الأساسية: `http://127.0.0.1:8000`)*

- **الفون الحقيقي (على نفس شبكة Wi-Fi اللابتوب):**
  - الأمر:
    ```bash
    uvicorn main:app --host 0.0.0.0 --port 8000 --reload
    ```
  - الـ URL: `http://<IP_اللاب>:8000/predict` *(مثال: `http://192.168.1.15:8000/predict` — لمعرفة IP اللابتوب اكتب `ipconfig` في Terminal وخذ **IPv4 Address**)*

---

### 2. تشغيل الفرونت إند (في Terminal تاني داخل فولدر `flutter`)

نفّذ أولاً:
```bash
flutter pub get