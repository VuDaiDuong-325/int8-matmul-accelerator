/* regver.c - chi DOC thanh ghi VERSION (0xA0000000+0x40) cua NPU. Khong ghi gi ca. */
#include <stdio.h>
#include <stdint.h>
#include <fcntl.h>
#include <unistd.h>
#include <sys/mman.h>

int main(void) {
    int fd = open("/dev/mem", O_RDWR | O_SYNC);
    if (fd < 0) { perror("open /dev/mem"); return 2; }
    volatile uint32_t *r = (volatile uint32_t *)mmap(0, 0x1000, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0xA0000000UL);
    if (r == MAP_FAILED) { perror("mmap"); close(fd); return 2; }
    printf("VERSION=0x%08x\n", r[0x40 / 4]);
    munmap((void *)r, 0x1000);
    close(fd);
    return 0;
}
