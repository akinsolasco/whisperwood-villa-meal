#ifndef WHISPERWOOD_DISPLAY_DATA_H
#define WHISPERWOOD_DISPLAY_DATA_H

struct DisplayData {
  char name[64];
  char room[24];
  char diet[8][32];
  int dietCount;
  char texture[8][32];
  int textureCount;
  char fluids[8][32];
  int fluidsCount;
  char note[96];
  char drinks[48];
};

#endif
