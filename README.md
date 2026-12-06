# completed tasks
1. barycentric
2. Phong Shading
3. Flat Shading
4. Gouraud Shading

# screenshots
<img width="500" alt="Screenshot 2026-12-05 225317" src="https://github.com/user-attachments/assets/d784f0de-1015-45c2-946f-8267bcd3aeb4" />

# how to complete these tasks
## Barycentric Coordinates
1. Calculate the area of triangle ABC: `float areaABC = (B.x - A.x) * (C.y - A.y) - (B.y - A.y) * (C.x - A.x);`
2. Calculate barycentric coordinates
```
    float alpha2D = ((B.x - P.x) * (C.y - P.y) - (B.y - P.y) * (C.x - P.x)) / areaABC;
    float beta2D  = ((C.x - P.x) * (A.y - P.y) - (C.y - P.y) * (A.x - P.x)) / areaABC;
    float gamma2D = 1.0 - alpha2D - beta2D;
```
3. Perspective-Correct Interpolation
```
    float wA = alpha2D / AW.w;
    float wB = beta2D  / BW.w;
    float wC = gamma2D / CW.w;
    float wSum = wA + wB + wC;

    float alpha = wA / wSum;
    float beta  = wB / wSum;
    float gamma = wC / wSum;
```
## Phong Shading
1. Calculate direction vector and reflection vector
```
        Vector3 N = w_normal.unit_vector();
        Vector3 L = Vector3.sub(light.transform.position, w_position).unit_vector();
        Vector3 V = Vector3.sub(cam.transform.position, w_position).unit_vector();

        float NdotL = max(0.0f, Vector3.dot(N, L));
        Vector3 R = Vector3.sub(N.mult(2.0f * NdotL), L).unit_vector();
        float RdotV = max(0.0f, Vector3.dot(R, V));
```
2. Calculate Ambient, Diffuse, and Specular components
```
        Vector3 ambient  = Ka.product(albedo);
        Vector3 diffuse  = lightColor.product(albedo).mult(Kd * NdotL);
        Vector3 specular = lightColor.mult(Ks * pow(RdotV, m));
```
3. Sum the lighting values
```
        Vector3 finalColor = ambient.add(diffuse).add(specular);
        float r = constrain(finalColor.x, 0.0f, 1.0f);
        float g = constrain(finalColor.y, 0.0f, 1.0f);
        float b = constrain(finalColor.z, 0.0f, 1.0f);
```
## Flat Shading
1. Calculate the clip-space coordinates (`gl_Position`) and world-space coordinates for the three vertices
```
        Vector3[] w_pos = new Vector3[3];
        for (int i = 0; i < 3; i++) {
            gl_Position[i] = MVP.mult(aVertexPosition[i].getVector4(1.0));
            w_pos[i] = M.mult(aVertexPosition[i].getVector4(1.0)).xyz();
        }
```
2. Calculate <ins>face normal</ins>
```
        Vector3 edge1 = Vector3.sub(w_pos[1], w_pos[0]);
        Vector3 edge2 = Vector3.sub(w_pos[2], w_pos[0]);
        Vector3 faceNormal = Vector3.cross(edge1, edge2).unit_vector();
```
3. Calculate the centroid of the triangle: `Vector3 centroid = w_pos[0].add(w_pos[1]).add(w_pos[2]).mult(1.0f / 3.0f);`
4. Calculate Phong lighting
```
        Light light = basic_light;
        Camera cam  = main_camera;
```
5. Calculate direction vector and reflection vector
```
        Vector3 L = Vector3.sub(light.transform.position, centroid).unit_vector();
        Vector3 V = Vector3.sub(cam.transform.position, centroid).unit_vector();

        float NdotL = max(0.0f, Vector3.dot(faceNormal, L));
        Vector3 R = Vector3.sub(faceNormal.mult(2.0f * NdotL), L).unit_vector();
        float RdotV = max(0.0f, Vector3.dot(R, V));
```
6. Calculate Ambient, Diffuse, and Specular components
```
        Vector3 lightColor = light.light_color.mult(light.intensity);
        Vector3 ambient  = Ka.product(albedo);
        Vector3 diffuse  = lightColor.product(albedo).mult(Kd * NdotL);
        Vector3 specular = lightColor.mult(Ks * pow(RdotV, m));
```
7. Sum the lighting values
```
        Vector3 finalColor = ambient.add(diffuse).add(specular);
        Vector4 faceColor = new Vector4(
            constrain(finalColor.x, 0.0f, 1.0f),
            constrain(finalColor.y, 0.0f, 1.0f),
            constrain(finalColor.z, 0.0f, 1.0f),
            1.0f
        );
```
### Tracing Discovery
1. In `GameObject::Draw`, the 2D array, `result`, returned by `vertexShader` is split into two parts
    - `result[0]` is for rasterization
    - `result[1...n]` are subjected to barycentric interpolation before being passed to `fragmentShader`
2. Implementing Flat Shading requires calculating a single color for the entire triangular face within `FlatVertexShader`. This color is then written into the return arrays for all three vertices.
3. Lighting is calculated only once per triangle.
## Gouraud Shading
1. Calculate lighting for each of the 3 vertices: `for (int i = 0; i < 3; i++)`
2. Transform vertex positions and <ins>vertex normals</ins> to world space
```
            Vector3 w_pos    = M.mult(aVertexPosition[i].getVector4(1.0)).xyz();
            Vector3 w_normal = M.mult(aVertexNormal[i].getVector4(0.0)).xyz().unit_vector();
```
3. Calculate direction vector and reflection vector
```
            Vector3 L = Vector3.sub(light.transform.position, w_pos).unit_vector();
            Vector3 V = Vector3.sub(cam.transform.position, w_pos).unit_vector();

            float NdotL = max(0.0f, Vector3.dot(w_normal, L));
            Vector3 R = Vector3.sub(w_normal.mult(2.0f * NdotL), L).unit_vector();
            float RdotV = max(0.0f, Vector3.dot(R, V));
```
4. Calculate Ambient, Diffuse, and Specular components
```
            Vector3 ambient  = Ka.product(albedo);
            Vector3 diffuse  = lightColor.product(albedo).mult(Kd * NdotL);
            Vector3 specular = lightColor.mult(Ks * pow(RdotV, m));
```
5. Sum the lighting values
```
            Vector3 finalColor = ambient.add(diffuse).add(specular);
            v_color[i] = new Vector4(
                constrain(finalColor.x, 0.0f, 1.0f),
                constrain(finalColor.y, 0.0f, 1.0f),
                constrain(finalColor.z, 0.0f, 1.0f),
                1.0f
            );
```
## The difference between these 3 shading methods
||Flat Shading|Gouraud Shading|Phong Shading|
| -------- | -------- | -------- |-|
|Lighting Calculation Frequency|Per-Triangle|Per-Vertex|Per-Pixel / Fragment
Normal vectors|Face Normal|Vertex Normal|Pixel normal vectors interpolated via barycentric coordinates
Interpolation Object|None (entire surface is the same color)|Color calculated at the vertex|Vertex world coordinates and normal vectors
Visual Effect | Noticeable faceted, polygonal appearance | Surface appears smooth| Smoothest and most refined
Computing Performance | Fastest | Medium | Most Demanding

