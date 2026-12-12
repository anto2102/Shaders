# Ultimate Cell Noise

A 3D cell (Voronoi / Worley) noise **Material Function for Unreal Engine** with a **distance-to-edge** output.

Unreal's built-in Voronoi gives you the distance to the nearest point, but no usable cell border. Subtracting F1 from F2 only approximates one. This function computes the real distance to the nearest cell border, so a threshold gives lines of uniform width.

![Material Function node](images/node.png)

🔗 **Material graph on BlueprintUE:** [Ultimate Cell Noise](https://blueprintue.com/blueprint/qco4-cx3/)

## Inputs

| Pin | Type | Notes |
|---|---|---|
| World Position (V3) | float3 | Any 3D position. Scale it to set the cell size |
| Disturbance (S) | float | Jitter of the points, 0 = regular grid, 1 = fully random. Clamped to 0 to 1 |
| Seed (S) | float | Changes the pattern |

## Outputs

| Pin | Meaning |
|---|---|
| Cell Gradient | return : a soft gradient around the cell points |
| Cell Distance to Edge | Distance to the nearest cell border |
| Cell Center Position | Position of the current cell center |
| Cell Center Direction | Vector from the cell center to the pixel |
| Distance to Nearest Point | Distance to the closest feature point (F1) |
| Distance to 2nd Nearest Point | Distance to the second closest point (F2) |

![Preview on a sphere: Cell Center Position, Distance to Edge, Distance to 2nd Cell, Position Relative to Cell, Cell Gradient, Distance to 1st Cell](images/outputs-preview.png)

*Preview on a sphere: Cell Center Position, Distance to Edge, Distance to 2nd Cell, Position Relative to Cell, Cell Gradient, Distance to 1st Cell.*

## How it works

1. **Pass 1** hashes the 27 cells around the pixel and finds the closest feature point.
2. **Pass 2** loops over the cells around that closest point and takes the smallest distance to the bisector plane between it and each neighbour. That is the exact distance to the cell border.

Details:
- Each cell is hashed with an integer hash on all three axes, so the pattern has no grid alignment, whatever the orientation of the surface it is sampled on.
- `EdgeRange = 2` (125 cells) is exact. `EdgeRange = 1` (27 cells) is cheaper but leaves small artifacts in about 1.5% of pixels in my tests.
- The cost is about 152 hash evaluations per pixel at the default range.

## ⚙️ Requirements

- **Unreal Engine 5.x**
- Material Functions use a **Custom node** (HLSL), so a **Shader Model 5** capable platform

## Credits

- Border-distance technique: Inigo Quilez, ["Voronoi - distances"](https://iquilezles.org/articles/voronoilines/). This is an independent implementation, not a copy of his code.
- Hash: PCG3D from Jarzynski and Olano, ["Hash Functions for GPU Rendering"](https://jcgt.org/published/0009/03/02/), JCGT 2020.

## License

MIT, see [`LICENSE`](../LICENSE).
