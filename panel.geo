// Abaqus Benchmarks Guide 1.3.3 - Explosively loaded cylindrical panel
// Half model (60 deg of the 120 deg panel), solid 20-node hexes, SI units (m).
//
// Axes: cylinder axis = y (0 ... 0.319 m). Panel centreline (symmetry plane) is
// theta = 0 along +x, i.e. the plane z = 0. Theta increases towards +z.
//
//   theta  0..30 deg, y 0..0.259 m  -> LOADED block  (explosive layer, body 1)
//   everything else                 -> UNLOADED      (body 2)
//
// Mesh presets (in-plane, whole 60 deg x 319 mm):
//   coarse  8 x 16 :  nc = 4, ny1 = 13, ny2 = 3
//   fine   16 x 32 :  nc = 8, ny1 = 26, ny2 = 6   (default)
// nt = layers through the thickness (>= 4 recommended for a plastic hinge).

Rm = 0.0746;          // mid-surface radius
t  = 0.00318;         // thickness
Ri = Rm - t/2;
Ro = Rm + t/2;
L   = 0.319;          // panel length
Ly1 = 0.259;          // loaded length measured from y = 0 end
Ly2 = L - Ly1;

nt  = 4;
nc  = 8;
ny1 = 26;
ny2 = 6;

Mesh.MshFileVersion = 2.2;
Mesh.ElementOrder = 2;
Mesh.SecondOrderIncomplete = 1;   // 20-node hexahedra
Mesh.RecombineAll = 1;

// ---- through-thickness line at theta = 0, y = 0
Point(1) = {Ri, 0, 0, 1};
Point(2) = {Ro, 0, 0, 1};
Line(1) = {1, 2};
Transfinite Curve{1} = nt + 1;

// ---- sweep about the y axis: 0-30 deg, then 30-60 deg (negative angle -> +z)
a1[] = Extrude {{0,1,0}, {0,0,0}, -Pi/6} { Line{1};     Layers{nc}; Recombine; };
a2[] = Extrude {{0,1,0}, {0,0,0}, -Pi/6} { Line{a1[0]}; Layers{nc}; Recombine; };

// ---- extrude axially: loaded length first, then the remaining strip
v1[] = Extrude {0, Ly1, 0} { Surface{a1[1]}; Layers{ny1}; Recombine; };   // loaded block
v2[] = Extrude {0, Ly1, 0} { Surface{a2[1]}; Layers{ny1}; Recombine; };
v3[] = Extrude {0, Ly2, 0} { Surface{v1[0]}; Layers{ny2}; Recombine; };
v4[] = Extrude {0, Ly2, 0} { Surface{v2[0]}; Layers{ny2}; Recombine; };

// ---- physical groups (numbers are the Elmer body / boundary ids)
e = 1e-6;
Physical Volume(1) = {v1[1]};                 // loaded
Physical Volume(2) = {v2[1], v3[1], v4[1]};   // unloaded

s3() = Surface In BoundingBox{Ri-e, -e,  -e,  Ro+e, L+e, e};                                  // symmetry plane z=0
s4() = Surface In BoundingBox{-1,   -e,  -1,   1,    e,   1};                                  // clamped end y=0
s5() = Surface In BoundingBox{-1,   L-e, -1,   1,    L+e, 1};                                  // clamped end y=L
s6() = Surface In BoundingBox{Ri*Cos(Pi/3)-e, -e, Ri*Sin(Pi/3)-e, Ro*Cos(Pi/3)+e, L+e, Ro*Sin(Pi/3)+e}; // clamped edge theta=60 deg
Physical Surface(3) = {s3()};
Physical Surface(4) = {s4()};
Physical Surface(5) = {s5()};
Physical Surface(6) = {s6()};

// outer (r = Ro) surface of the loaded block: theta 0-30 deg, y 0-Ly1 -> pressure pulse
s7() = Surface In BoundingBox{Ro*Cos(Pi/6)-e, -e, -e, Ro+e, Ly1+e, Ro*Sin(Pi/6)+e};
Physical Surface(7) = {s7()};
