#include <cstdio>
#include <cstdlib>
#include "drive/floppy_image.h"

int main(int argc, char** argv)
{
    if (argc < 2) { printf("usage: mkblank out.img\n"); return 1; }
    u32 size = 0;
    u8* img = FloppyImage::CreateBlank(FLOPPY_BLANK_2HD_1232, true, &size);
    if (!img || size == 0) { printf("CreateBlank failed\n"); return 2; }
    FILE* f = fopen(argv[1], "wb");
    if (!f) { printf("cannot write\n"); return 3; }
    fwrite(img, 1, size, f);
    fclose(f);
    printf("wrote %s (%u bytes)\n", argv[1], size);
    delete[] img;
    return 0;
}
