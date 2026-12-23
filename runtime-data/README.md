# Runtime data

Files the application reads at run time from beside the executable. Each build
output `bin/` gets a junction to this directory at build time.

Contents are not committed (size and privacy). After cloning, place a NIfTI
volume here named `sample-volume.nii.gz` (any public sample or your own scan);
`src/main.cpp` reads that name. Without it the viewer opens with an empty scene.
