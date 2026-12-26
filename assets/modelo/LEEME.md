`tinyclip_vit_m32.tflite`: codificador de imágenes de TinyCLIP ViT-M/32 (Microsoft), licencia MIT.
Origen: https://huggingface.co/timm/vit_medium_patch32_clip_224.tinyclip_laion400m
Convertido con `litert-torch` y reducido a 8 bits con `ai-edge-quantizer` (`dynamic_wi8_afp32`).
Entrada: 1×224×224×3 con valores de 0 a 1 (la normalización va dentro). Salida: 512 números, normalizada.
SHA-256: 45e6548aee42b9c4c28e7035142f4d3aaa6e5bc0d406afa19c4e3e7ca612986e
