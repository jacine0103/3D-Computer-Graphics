public class Camera extends GameObject {
    Matrix4 projection = new Matrix4();
    Matrix4 worldView = new Matrix4();
    int wid;
    int hei;
    float near;
    float far;

    Camera() {
        wid = 256;
        hei = 256;
        worldView.makeIdentity();
        projection.makeIdentity();
        transform.position = new Vector3(0, 0, -50);
        name = "Camera";
    }

    Matrix4 inverseProjection() {
        Matrix4 invProjection = Matrix4.Zero();
        float a = projection.m[0];
        float b = projection.m[5];
        float c = projection.m[10];
        float d = projection.m[11];
        float e = projection.m[14];
        invProjection.m[0] = 1.0f / a;
        invProjection.m[5] = 1.0f / b;
        invProjection.m[11] = 1.0f / e;
        invProjection.m[14] = 1.0f / d;
        invProjection.m[15] = -c / (d * e);
        return invProjection;
    }

    Matrix4 Matrix() {
        return projection.mult(worldView);
    }

    void setSize(int w, int h, float n, float f) {
        wid = w;
        hei = h;
        near = n;
        far = f;
        // TODO HW3
        // This function takes four parameters, which are the width of the screen, the
        // height of the screen
        // the near plane and the far plane of the camera.
        // Where GH_FOV has been declared as a global variable.
        // Finally, pass the result into projection matrix.
        
        float aspect = (float) w / (float) h;
        float s = 1.0f / tan(radians(GH_FOV) * 0.5f);
    
        projection = Matrix4.Zero();
        projection.m[0]  = s / aspect;
        projection.m[5]  = s;
        projection.m[10] = (f + n) / (f - n);
        projection.m[11] = -(2.0f * f * n) / (f - n);
        projection.m[14] = 1.0f;
    }

    void setPositionOrientation(Vector3 pos, float rotX, float rotY) {
        worldView = Matrix4.RotX(rotX).mult(Matrix4.RotY(rotY)).mult(Matrix4.Trans(pos.mult(-1)));
    }

    void setPositionOrientation() {
        worldView = Matrix4.RotX(transform.rotation.x).mult(Matrix4.RotY(transform.rotation.y))
                .mult(Matrix4.Trans(transform.position.mult(-1)));
    }

    void setPositionOrientation(Vector3 pos, Vector3 lookat) {
        // TODO HW3
        // This function takes two parameters, which are the position of the camera and
        // the point the camera is looking at.
        // We uses topVector = (0,1,0) to calculate the eye matrix.
        // Finally, pass the result into worldView matrix.

        Vector3 topVector = new Vector3(0, 1, 0);

        // 1. Compute orthonormal camera basis vectors (z, x, y)
        Vector3 z = Vector3.sub(lookat, pos);
        z.normalize();
    
        Vector3 x = Vector3.cross(topVector, z);
        x.normalize();
    
        Vector3 y = Vector3.cross(z, x);
        y.normalize();
    
        // 2. Construct the View Matrix (R^T * T^-1)
        worldView = Matrix4.Identity();
        worldView.m[0] = x.x();  worldView.m[1] = x.y();  worldView.m[2]  = x.z();  worldView.m[3]  = -Vector3.dot(x, pos);
        worldView.m[4] = y.x();  worldView.m[5] = y.y();  worldView.m[6]  = y.z();  worldView.m[7]  = -Vector3.dot(y, pos);
        worldView.m[8] = z.x();  worldView.m[9] = z.y();  worldView.m[10] = z.z();  worldView.m[11] = -Vector3.dot(z, pos);
        worldView.m[12] = 0.0f;  worldView.m[13] = 0.0f;  worldView.m[14] = 0.0f;
    }
}
