# screenshots
### Model Transformation (Model Matrix)
<img width="500" alt="Screenshot 2026-11-27 004207" src="https://github.com/user-attachments/assets/c08be787-b04c-4392-85d2-fa0ea41ebe25" />

### Perspective Rendering (Projection Matrix)
<img width="500" alt="Screenshot 2026-11-27 011031" src="https://github.com/user-attachments/assets/0d0e9353-e840-481b-b313-3ff7179e19fd" />

### Depth Buffer
<img width="500" alt="Screenshot 2026-11-28 033719" src="https://github.com/user-attachments/assets/cf83059f-faf5-478d-b3a6-2f9730976e62" />

### Backculling
<img width="500" alt="Screenshot 2026-11-28 035921" src="https://github.com/user-attachments/assets/4a3e194d-b051-4bfc-b080-8f9f37707f15" />

# how to complete these tasks
### Model Transformation (Model Matrix)
order (translation, rotation, scaling): `return T.mult(R).mult(S);`
### Camera Transformation (View Matrix)
1. Compute orthonormal camera basis vectors
```
        Vector3 z = Vector3.sub(pos, lookat);
        z.normalize();
    
        Vector3 x = Vector3.cross(topVector, z);
        x.normalize();
    
        Vector3 y = Vector3.cross(z, x);
        y.normalize();
```
2. View Matrix = R<sup>T</sup> * T<sup>-1</sup>
```
        worldView = Matrix4.Identity();
        worldView.m[0] = x.x();  worldView.m[1] = x.y();  worldView.m[2]  = x.z();  worldView.m[3]  = -Vector3.dot(x, pos);
        worldView.m[4] = y.x();  worldView.m[5] = y.y();  worldView.m[6]  = y.z();  worldView.m[7]  = -Vector3.dot(y, pos);
        worldView.m[8] = z.x();  worldView.m[9] = z.y();  worldView.m[10] = z.z();  worldView.m[11] = -Vector3.dot(z, pos);
        worldView.m[12] = 0.0f;  worldView.m[13] = 0.0f;  worldView.m[14] = 0.0f;   worldView.m[15] = 1.0f;
```
### Perspective Rendering (Projection Matrix)

$$
\text{Projection Matrix} = \begin{bmatrix}
\frac{1}{\tan(FOV / 2) \cdot aspect} & 0 & 0 & 0 \\
0 & \frac{1}{\tan(FOV / 2)} & 0 & 0 \\
0 & 0 & \frac{-(f + n)}{f-n} & \frac{-2fn}{f-n} \\
0 & 0 & -1 & 0
\end{bmatrix}
$$

```
        float aspect = (float) w / (float) h;
        float s = 1.0f / tan(radians(GH_FOV) * 0.5f);
    
        projection = Matrix4.Zero();
        projection.m[0]  = s / aspect;
        projection.m[5]  = s;
        projection.m[10] = -(f + n) / (f - n);
        projection.m[11] = -(2.0f * f * n) / (f - n);
        projection.m[14] = -1.0f;
```
