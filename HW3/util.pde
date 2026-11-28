public void CGLine(float x1, float y1, float x2, float y2) {
    stroke(0);
    line(x1, y1, x2, y2);
}

public boolean outOfBoundary(float x, float y) {
    if (x < 0 || x >= width || y < 0 || y >= height)
        return true;
    return false;
}

public void drawPoint(float x, float y, color c) {
    int index = (int) y * width + (int) x;
    if (outOfBoundary(x, y))
        return;
    pixels[index] = c;
}

public float distance(Vector3 a, Vector3 b) {
    Vector3 c = a.sub(b);
    return sqrt(Vector3.dot(c, c));
}

boolean pnpoly(float x, float y, Vector3[] vertexes) {
    // TODO HW2
    // You need to check the coordinate p(x,v) if inside the vertexes.

    boolean inside = false;
    int n = vertexes.length;
    
    for (int i = 0, j = n - 1; i < n; j = i++) {
      float xi = vertexes[i].x, yi = vertexes[i].y;
      float xj = vertexes[j].x, yj = vertexes[j].y;
      
      // Check if the horizontal ray intersects the edge between vertex j and vertex i
      boolean intersect = ((yi > y) != (yj > y)) &&
                          (x < (xj - xi) * (y - yi) / (yj - yi) + xi);
                          
      if (intersect) {
        inside = !inside;
      }
    }
    
    return inside;
}

public Vector3[] findBoundBox(Vector3[] v) {    
    // TODO HW2
    // You need to find the bounding box of the vertexes v.

    Vector3 recordminV = new Vector3(Float.POSITIVE_INFINITY);
    Vector3 recordmaxV = new Vector3(Float.NEGATIVE_INFINITY);
    
    for (Vector3 vertex : v) {
        recordminV.x = Math.min(recordminV.x, vertex.x);
        recordminV.y = Math.min(recordminV.y, vertex.y);
        recordminV.z = Math.min(recordminV.z, vertex.z);

        recordmaxV.x = Math.max(recordmaxV.x, vertex.x);
        recordmaxV.y = Math.max(recordmaxV.y, vertex.y);
        recordmaxV.z = Math.max(recordmaxV.z, vertex.z);
    }
    
    Vector3[] result = { recordminV, recordmaxV };
    return result;
}

public Vector3[] Sutherland_Hodgman_algorithm(Vector3[] points, Vector3[] boundary) {
    ArrayList<Vector3> input = new ArrayList<Vector3>();
    ArrayList<Vector3> output = new ArrayList<Vector3>();
    for (int i = 0; i < points.length; i += 1) {
        input.add(points[i]);
    }

    // TODO HW2
    // You need to implement the Sutherland Hodgman Algorithm in this section.
    // The function you pass 2 parameter. One is the vertexes of the shape "points".
    // And the other is the vertexes of the "boundary".
    // The output is the vertexes of the polygon.

    if (input.size() == 0 || boundary.length < 3) {
      return new Vector3[0];
    }
    
    // Determine boundary winding order using the shoelace formula
    float signedArea = 0;
    for (int i = 0; i < boundary.length; i++) {
      Vector3 curr = boundary[i];
      Vector3 next = boundary[(i + 1) % boundary.length];
      signedArea += (curr.x * next.y - next.x * curr.y);
    }
    float orientation = (signedArea >= 0) ? 1.0f : -1.0f;

    // Iterate through each clipping edge (A -> B) of the boundary
    for (int i = 0; i < boundary.length; i++) {
      Vector3 A = boundary[i];
      Vector3 B = boundary[(i + 1) % boundary.length];
  
      output = new ArrayList<Vector3>();
      if (input.size() == 0) break;
  
      Vector3 S = input.get(input.size() - 1);
      for (int j = 0; j < input.size(); j++) {
        Vector3 E = input.get(j);
  
        if (isInside(E, A, B, orientation)) {
          if (!isInside(S, A, B, orientation)) {
            output.add(computeIntersection(S, E, A, B));
          }
          output.add(E);
        } else if (isInside(S, A, B, orientation)) {
          output.add(computeIntersection(S, E, A, B));
        }
  
        S = E;
      }
      input = output;
    }

    Vector3[] result = new Vector3[output.size()];
    for (int i = 0; i < result.length; i += 1) {
        result[i] = output.get(i);
    }
    return result;
}

public float getDepth(float x, float y, Vector3[] vertex) {
    // TODO HW3
    // You need to calculate the depth (z) in the triangle (vertex) based on the
    // positions x and y. and return the z value;

    Vector3 a = vertex[0];
    Vector3 b = vertex[1];
    Vector3 c = vertex[2];

    // Twice the signed area of the whole triangle (2D cross product)
    float area = (b.x - a.x) * (c.y - a.y) - (c.x - a.x) * (b.y - a.y);
    if (abs(area) < 1e-6) return Float.MAX_VALUE; // degenerate triangle: treat as infinitely far

    // Barycentric weights: sub-triangle area opposite each vertex / total area
    float w0 = ((b.x - x) * (c.y - y) - (c.x - x) * (b.y - y)) / area; // PBC
    float w1 = ((c.x - x) * (a.y - y) - (a.x - x) * (c.y - y)) / area; // PCA
    float w2 = 1.0 - w0 - w1;                                          // PAB

    // Interpolate z
    return w0 * a.z + w1 * b.z + w2 * c.z;
}

float[] barycentric(Vector3 P, Vector4[] verts) {

    Vector3 A = verts[0].homogenized();
    Vector3 B = verts[1].homogenized();
    Vector3 C = verts[2].homogenized();

    // TODO HW4
    // Calculate the barycentric coordinates of point P in the triangle verts using
    // the barycentric coordinate system.

    float[] result = { 0.0, 0.0, 0.0 };

    return result;
}

boolean isInside(Vector3 P, Vector3 A, Vector3 B, float orientation) {
  float crossProduct = (B.x - A.x) * (P.y - A.y) - (B.y - A.y) * (P.x - A.x);
  return (crossProduct * orientation) >= 0;
}

Vector3 computeIntersection(Vector3 S, Vector3 E, Vector3 A, Vector3 B) {
  float dx1 = E.x - S.x;
  float dy1 = E.y - S.y;
  float dx2 = B.x - A.x;
  float dy2 = B.y - A.y;

  float denom = dx1 * dy2 - dy1 * dx2;
  if (abs(denom) < 1e-6) {
    return E;
  }

  float t = ((A.x - S.x) * dy2 - (A.y - S.y) * dx2) / denom;
  float ix = S.x + t * dx1;
  float iy = S.y + t * dy1;
  
  return new Vector3(ix, iy, S.z);
}
