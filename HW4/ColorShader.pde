public class PhongVertexShader extends VertexShader {
    Vector4[][] main(Object[] attribute, Object[] uniform) {
        Vector3[] aVertexPosition = (Vector3[]) attribute[0];
        Vector3[] aVertexNormal = (Vector3[]) attribute[1];
        Matrix4 MVP = (Matrix4) uniform[0];
        Matrix4 M = (Matrix4) uniform[1];
        Vector4[] gl_Position = new Vector4[3];
        Vector4[] w_position = new Vector4[3];
        Vector4[] w_normal = new Vector4[3];

        for (int i = 0; i < gl_Position.length; i++) {
            gl_Position[i] = MVP.mult(aVertexPosition[i].getVector4(1.0));
            w_position[i] = M.mult(aVertexPosition[i].getVector4(1.0));
            w_normal[i] = M.mult(aVertexNormal[i].getVector4(0.0));
        }

        Vector4[][] result = { gl_Position, w_position, w_normal };

        return result;
    }
}

public class PhongFragmentShader extends FragmentShader {
    Vector4 main(Object[] varying) {
        Vector3 position = (Vector3) varying[0];
        Vector3 w_position = (Vector3) varying[1];
        Vector3 w_normal = (Vector3) varying[2];
        Vector3 albedo = (Vector3) varying[3];
        Vector3 kdksm = (Vector3) varying[4];
        Light light = basic_light;
        Camera cam = main_camera;

        // TODO HW4
        // In this section, we have passed in all the variables you need.
        // Please use these variables to calculate the result of Phong shading
        // for that point and return it to GameObject for rendering

        // 1. Retrieve material parameters
        float Kd = kdksm.x;
        float Ks = kdksm.y;
        float m  = kdksm.z;
        Vector3 Ka = new Vector3(0.3, 0.3, 0.3); 

        // 2. Calculate and normalize the direction vectors
        Vector3 N = w_normal.unit_vector();
        Vector3 L = Vector3.sub(light.transform.position, w_position).unit_vector();
        Vector3 V = Vector3.sub(cam.transform.position, w_position).unit_vector();

        // Calculate the reflection vector R = 2 * (N · L) * N - L
        float NdotL = max(0.0f, Vector3.dot(N, L));
        Vector3 R = Vector3.sub(N.mult(2.0f * NdotL), L).unit_vector();
        float RdotV = max(0.0f, Vector3.dot(R, V));

        // 3. Get the light source color and intensity
        Vector3 lightColor = light.light_color.mult(light.intensity);

        // 4. Calculate Ambient, Diffuse, and Specular components
        Vector3 ambient  = Ka.product(albedo);
        Vector3 diffuse  = lightColor.product(albedo).mult(Kd * NdotL);
        Vector3 specular = lightColor.mult(Ks * pow(RdotV, m));

        // 5. Sum the values and clamp to the [0.0, 1.0] range to prevent color overflow 
        // (which could result in black or abnormal colors)
        Vector3 finalColor = ambient.add(diffuse).add(specular);
        float r = constrain(finalColor.x, 0.0f, 1.0f);
        float g = constrain(finalColor.y, 0.0f, 1.0f);
        float b = constrain(finalColor.z, 0.0f, 1.0f);

        return new Vector4(r, g, b, 1.0f);
    }
}

public class FlatVertexShader extends VertexShader {
    Vector4[][] main(Object[] attribute, Object[] uniform) {
        Vector3[] aVertexPosition = (Vector3[]) attribute[0];
        Matrix4 MVP = (Matrix4) uniform[0];
        Vector4[] gl_Position = new Vector4[3];
        
        Matrix4 M   = (Matrix4) uniform[1];
        Vector3 albedo = (Vector3) uniform[2];
        Vector3 kdksm  = (Vector3) uniform[3];
        Vector3 Ka     = (Vector3) uniform[4];
        Vector4[] v_color     = new Vector4[3];

        // TODO HW4
        // Here you have to complete Flat shading.
        // We have instantiated the relevant Material, and you may be missing some
        // variables.
        // Please refer to the templates of Phong Material and Phong Shader to complete
        // this part.

        // Note: Here the first variable must return the position of the vertex.
        // Subsequent variables will be interpolated and passed to the fragment shader.
        // The return value must be a Vector4.

        // 1. Calculate the clip-space coordinates (gl_Position) 
        // and world-space coordinates for the three vertices
        Vector3[] w_pos = new Vector3[3];
        for (int i = 0; i < 3; i++) {
            gl_Position[i] = MVP.mult(aVertexPosition[i].getVector4(1.0));
            w_pos[i] = M.mult(aVertexPosition[i].getVector4(1.0)).xyz();
        }

        // 2. Calculate the face normal
        Vector3 edge1 = Vector3.sub(w_pos[1], w_pos[0]);
        Vector3 edge2 = Vector3.sub(w_pos[2], w_pos[0]);
        Vector3 faceNormal = Vector3.cross(edge1, edge2).unit_vector();

        // 3. Calculate the centroid of the triangle to serve as 
        // the representative world-space coordinate for the face.
        Vector3 centroid = w_pos[0].add(w_pos[1]).add(w_pos[2]).mult(1.0f / 3.0f);

        // 4. Perform a Phong lighting calculation (Per-Triangle)
        Light light = basic_light;
        Camera cam  = main_camera;

        float Kd = kdksm.x;
        float Ks = kdksm.y;
        float m  = kdksm.z;

        Vector3 L = Vector3.sub(light.transform.position, centroid).unit_vector();
        Vector3 V = Vector3.sub(cam.transform.position, centroid).unit_vector();

        float NdotL = max(0.0f, Vector3.dot(faceNormal, L));
        Vector3 R = Vector3.sub(faceNormal.mult(2.0f * NdotL), L).unit_vector();
        float RdotV = max(0.0f, Vector3.dot(R, V));

        Vector3 lightColor = light.light_color.mult(light.intensity);
        Vector3 ambient  = Ka.product(albedo);
        Vector3 diffuse  = lightColor.product(albedo).mult(Kd * NdotL);
        Vector3 specular = lightColor.mult(Ks * pow(RdotV, m));

        Vector3 finalColor = ambient.add(diffuse).add(specular);
        Vector4 faceColor = new Vector4(
            constrain(finalColor.x, 0.0f, 1.0f),
            constrain(finalColor.y, 0.0f, 1.0f),
            constrain(finalColor.z, 0.0f, 1.0f),
            1.0f
        );

        // 5. Assign the same face color to all three vertices
        for (int i = 0; i < 3; i++) {
            v_color[i] = faceColor;
        }

        Vector4[][] result = { gl_Position, v_color };

        return result;
    }
}

public class FlatFragmentShader extends FragmentShader {
    Vector4 main(Object[] varying) {
        Vector3 position = (Vector3) varying[0];
        Vector4 color1   = (Vector4) varying[1];
        // TODO HW4
        // Here you have to complete Flat shading.
        // We have instantiated the relevant Material, and you may be missing some
        // variables.
        // Please refer to the templates of Phong Material and Phong Shader to complete
        // this part.

        // Note : In the fragment shader, the first 'varying' variable must be its
        // screen position.
        // Subsequent variables will be received in order from the vertex shader.
        // Additional variables needed will be passed by the material later.

        // Directly output the face color calculated by the Vertex Shader
        return color1;
    }
}

public class GouraudVertexShader extends VertexShader {
    Vector4[][] main(Object[] attribute, Object[] uniform) {
        Vector3[] aVertexPosition = (Vector3[]) attribute[0];
        Matrix4 MVP = (Matrix4) uniform[0];

        Vector4[] gl_Position = new Vector4[3];

        Vector3[] aVertexNormal   = (Vector3[]) attribute[1];
        Matrix4 M      = (Matrix4) uniform[1];
        Vector3 albedo = (Vector3) uniform[2];
        Vector3 kdksm  = (Vector3) uniform[3];
        Vector3 Ka     = (Vector3) uniform[4];
        Vector4[] v_color     = new Vector4[3];

        Light light = basic_light;
        Camera cam  = main_camera;

        float Kd = kdksm.x;
        float Ks = kdksm.y;
        float m  = kdksm.z;
        Vector3 lightColor = light.light_color.mult(light.intensity);

        // TODO HW4
        // Here you have to complete Gouraud shading.
        // We have instantiated the relevant Material, and you may be missing some
        // variables.
        // Please refer to the templates of Phong Material and Phong Shader to complete
        // this part.

        // Note: Here the first variable must return the position of the vertex.
        // Subsequent variables will be interpolated and passed to the fragment shader.
        // The return value must be a Vector4.

        // Calculate lighting for each of the 3 vertices (Per-Vertex)
        for (int i = 0; i < 3; i++) {
            gl_Position[i] = MVP.mult(aVertexPosition[i].getVector4(1.0));

            // Transform vertex positions and vertex normals to world space
            Vector3 w_pos    = M.mult(aVertexPosition[i].getVector4(1.0)).xyz();
            Vector3 w_normal = M.mult(aVertexNormal[i].getVector4(0.0)).xyz().unit_vector();

            Vector3 L = Vector3.sub(light.transform.position, w_pos).unit_vector();
            Vector3 V = Vector3.sub(cam.transform.position, w_pos).unit_vector();

            float NdotL = max(0.0f, Vector3.dot(w_normal, L));
            Vector3 R = Vector3.sub(w_normal.mult(2.0f * NdotL), L).unit_vector();
            float RdotV = max(0.0f, Vector3.dot(R, V));

            Vector3 ambient  = Ka.product(albedo);
            Vector3 diffuse  = lightColor.product(albedo).mult(Kd * NdotL);
            Vector3 specular = lightColor.mult(Ks * pow(RdotV, m));

            Vector3 finalColor = ambient.add(diffuse).add(specular);
            v_color[i] = new Vector4(
                constrain(finalColor.x, 0.0f, 1.0f),
                constrain(finalColor.y, 0.0f, 1.0f),
                constrain(finalColor.z, 0.0f, 1.0f),
                1.0f
            );
        }

        Vector4[][] result = { gl_Position, v_color };

        return result;
    }
}

public class GouraudFragmentShader extends FragmentShader {
    Vector4 main(Object[] varying) {
        Vector3 position = (Vector3) varying[0];
        Vector4 color1   = (Vector4) varying[1];

        // TODO HW4
        // Here you have to complete Gouraud shading.
        // We have instantiated the relevant Material, and you may be missing some
        // variables.
        // Please refer to the templates of Phong Material and Phong Shader to complete
        // this part.

        // Note : In the fragment shader, the first 'varying' variable must be its
        // screen position.
        // Subsequent variables will be received in order from the vertex shader.
        // Additional variables needed will be passed by the material later.

        // Directly return the color after barycentric coordinate interpolation
        return color1;
    }
}
