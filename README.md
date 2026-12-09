# MATLAB Object Classifier — classical image processing

Rotation- and scale-invariant detection and classification of everyday objects (**coins, pens and glasses**) using morphological image processing and geometric descriptors in MATLAB. No machine learning: a hand-calibrated decision tree on shape features.

Final course project, Biomedical Engineering, Universitat de Girona (UdG).
**Authors:** Sergi Bueno Pont · Jan de Tuero Caballero

![Detections on the original image](figures/03_deteccio_original.png)

## How it works

1. **Preprocessing** — resize to 800×600, grayscale, binarize (threshold 0.45).
2. **Morphology** — `imfill` (fill holes, e.g. the lenses of the glasses) → `bwareaopen` (remove background noise < 150 px) → `imclose` with a disk of radius 3 (close small gaps inside objects).
3. **Labelling and features** — `regionprops` per connected component; only rotation- and scale-invariant features are used: **circularity** and **eccentricity**.
4. **Classification** — decision tree:
   - circularity > 0.75 → **Coin**
   - else eccentricity > 0.98 → **Pen**
   - else → **Glasses**
5. **Output** — bounding boxes, centroids and labels drawn on both the binary and the original image.

![Preprocessing steps](figures/01_preprocessat.png)

## Dataset

40 photos taken with a phone on a dark, uniform background (`imatges/`): 20 used to tune the thresholds and 20 kept for testing. Objects were moved, rotated and placed at different distances to check rotation and scale invariance.

## Results

On the 20 test images all coins, pens and glasses were detected and classified correctly (100 % accuracy on standard images), with processing time per image that is effectively instantaneous.

## Usage

Requires MATLAB with the Image Processing Toolbox (R2020a or later for `exportgraphics`).

```matlab
demo_una_imatge      % one image: preprocessing steps + detections
processar_dataset    % all images in imatges/ → annotated PNGs + resultats/recompte.csv
```

| File | Purpose |
|---|---|
| `classificar_objectes.m` | Core function: preprocessing, features and classification |
| `dibuixar_deteccions.m` | Draws bounding boxes, centroids and labels |
| `demo_una_imatge.m` | Demo on a single image |
| `processar_dataset.m` | Batch processing of the whole dataset |
| `practica_final.mlx` | Original live script submitted for the course |
| `docs/informe.pdf` | Full project report (Catalan) |

Code comments are in Catalan.

## Limitations and future work

- Depends on good lighting and a dark, uniform background.
- Thresholds are set by hand: a new object (e.g. a thick marker) would likely be misclassified as a pen.
- Next step: replace the manual rules with a trained classifier (`fitctree`, `fitcknn`) on features from a larger dataset.
