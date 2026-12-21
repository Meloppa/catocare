# CatoCare (Flutter)
1. Colab: run export_model_colab.py -> download catocare.tflite, put it at assets/model/catocare.tflite
2. Edit assets/model/labels.txt so the order EXACTLY matches model.names printed in Colab.
3. Push this folder to a GitHub repo (branch main). Actions > Build APK > download catocare-apk > app-release.apk.
4. Copy the .apk to an Android phone, allow "install unknown apps", install.
Local build alternative: flutter create --platforms=android . ; set minSdk 26 ; flutter build apk --release
