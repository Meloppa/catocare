# Run in Colab AFTER training. Exports the 70:10:20 YOLOv8n-cls best.pt to TFLite.
!pip -q install ultralytics tensorflow
from ultralytics import YOLO
import glob, shutil
best = sorted(glob.glob('/content/**/weights/best.pt', recursive=True))
print(best)                      # choose your YOLOv8n-cls 70_10_20 run
model = YOLO(best[0])            # <-- change index if needed
print(model.names)               # CLASS ORDER -> copy into assets/model/labels.txt, one per line
path = model.export(format='tflite', imgsz=224)   # float32 .tflite
print(path)
shutil.copy(path if str(path).endswith('.tflite') else glob.glob(str(path)+'/*float32.tflite')[0], '/content/catocare.tflite')
from google.colab import files; files.download('/content/catocare.tflite')
