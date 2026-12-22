# Colab cell: pick example photos per class from YOUR dataset (train split) for the Info page.
# Output: example_images.zip containing healthy_01.jpg, flea_01.jpg, ringworm_01.jpg, scabies_01.jpg ...
import glob, os, random, shutil
from PIL import Image

N = 6                      # photos per class
random.seed(1)

# find a 'train' folder that has the 4 class sub-folders
train = None
for d in glob.glob('/content/**/train', recursive=True):
    subs = [x for x in os.listdir(d) if os.path.isdir(os.path.join(d, x))]
    if len(subs) == 4:
        train = d; break
print('train folder:', train)

keymap = {'heal': 'healthy', 'flea': 'flea', 'ring': 'ringworm', 'scab': 'scabies'}
out = '/content/example_images'
shutil.rmtree(out, ignore_errors=True); os.makedirs(out)

for cls in sorted(os.listdir(train)):
    key = next(v for k, v in keymap.items() if k in cls.lower())
    files = [f for f in glob.glob(f'{train}/{cls}/*') if f.lower().endswith(('.jpg', '.jpeg', '.png'))]
    for i, f in enumerate(random.sample(files, min(N, len(files))), 1):
        im = Image.open(f).convert('RGB'); im.thumbnail((700, 700))
        im.save(f'{out}/{key}_{i:02d}.jpg', quality=85)
    print(cls, '->', key, len(files), 'images available')

shutil.make_archive('/content/example_images', 'zip', out)
from google.colab import files as colab_files
colab_files.download('/content/example_images.zip')
