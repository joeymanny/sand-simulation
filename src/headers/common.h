#pragma once

// May become mutable later. If not, turn into #define.
inline constexpr int SCREEN_WIDTH = 640;
inline constexpr int SCREEN_HEIGHT = 480;
inline double airResistanceSubMod = 0.5; // Higher is more resistance
inline double bounceVelocityLossMod = 0.2; // Higher is more velocity loss
