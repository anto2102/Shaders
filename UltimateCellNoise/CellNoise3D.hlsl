// Ultimate Cell Noise
// Inputs : float3 UV
//          float Disturbance
//          float Seed
// Return : float Cell Gradient
// Outputs: float CellEdgeDist
//          float3 CellCenter
//          float3 Direction
//          float NearestPtDist1st
//          float NearestPtDist2nd
//
// Border-distance technique: Inigo Quilez, "Voronoi - distances" (iquilezles.org/articles/voronoilines).
// Hash: PCG3D, Jarzynski & Olano, "Hash Functions for GPU Rendering", JCGT 2020.

const int EdgeRange = 2;
// EdgeRange = 1 : cheap (27 cells)
// EdgeRange = 2 : exact (125 cells)

uint  SeedU     = asuint(Seed);
float3 BaseCell = floor(UV);

float  MinDist      = 1e9;
float  Min2Dist     = 1e9;
float3 ClosestPoint = float3(0, 0, 0);
float3 ClosestCell  = BaseCell;
Direction = float3(0, 0, 0);

// Find closest point
for (int z = -1; z <= 1; z++)
{
    for (int y = -1; y <= 1; y++)
    {
        for (int x = -1; x <= 1; x++)
        {
            float3 Cell = BaseCell + float3(x, y, z);

            // PCG3D integer hash
            uint3 h = uint3(int3(Cell)) * 1664525u + 1013904223u;
            h += SeedU * uint3(747796405u, 2891336453u, 277803737u);
            h.x += h.y * h.z;  h.y += h.z * h.x;  h.z += h.x * h.y;
            h ^= h >> 16u;
            h.x += h.y * h.z;  h.y += h.z * h.x;  h.z += h.x * h.y;

            float3 Pt  = Cell + float3(h >> 8u) * (Disturbance / 16777216.0);
            float3 Dir = Pt - UV;
            float  d   = dot(Dir, Dir);

            if (d < MinDist)
            {
                Min2Dist     = MinDist;
                MinDist      = d;
                ClosestPoint = Pt;
                ClosestCell  = Cell;
                Direction    = Dir;
            }
            else if (d < Min2Dist)
            {
                Min2Dist = d;
            }
        }
    }
}
float EdgeDist = 1e9;

// Find point for distance to the nearest cell border
for (int k = -EdgeRange; k <= EdgeRange; k++)
{
    for (int j = -EdgeRange; j <= EdgeRange; j++)
    {
        for (int i = -EdgeRange; i <= EdgeRange; i++)
        {
            float3 Cell = ClosestCell + float3(i, j, k);

            uint3 h = uint3(int3(Cell)) * 1664525u + 1013904223u;
            h += SeedU * uint3(747796405u, 2891336453u, 277803737u);
            h.x += h.y * h.z;  h.y += h.z * h.x;  h.z += h.x * h.y;
            h ^= h >> 16u;
            h.x += h.y * h.z;  h.y += h.z * h.x;  h.z += h.x * h.y;

            float3 Pt   = Cell + float3(h >> 8u) * (Disturbance / 16777216.0);
            float3 Diff = Pt - ClosestPoint;
            float  L2   = dot(Diff, Diff);

            if (L2 > 1e-6)// skips the closest point itself
            {
                EdgeDist = min(EdgeDist, dot(0.5 * (Pt + ClosestPoint) - UV, Diff * rsqrt(L2)));
            }
        }
    }
}

CellEdgeDist     = EdgeDist;
CellCenter       = ClosestPoint;
NearestPtDist1st = MinDist;
NearestPtDist2nd = Min2Dist;
return sqrt(MinDist);