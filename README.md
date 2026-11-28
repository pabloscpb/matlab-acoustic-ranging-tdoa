Acoustic Ranging & TDOA Localization (MATLAB)

MATLAB scripts for short-range acoustic distance and 2D TDOA estimation using spread-spectrum sequences:
- Barker-code ranging: Baseband demodulation, cross-correlation peak detection, and time-of-flight distance estimation from acoustic recordings.
- Gold-code TDOA localization: Generates oversampled Gold codes with root-raised-cosine pulse shaping, performs complex baseband correlation with parabolic sub-sample interpolation, and estimates TDOA/angle geometry from a stereo microphone capture.

Notes and dependencies:
- Requires external helper functions (cbarker, genera_codigos_GPS, interpolacion_parabolica) and input WAV recordings.
