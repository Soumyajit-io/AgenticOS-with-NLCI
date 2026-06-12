nasm -f bin boot.asm -o boot.bin
nasm -f bin kernal.asm -o kernel.bin
cat boot.bin kernel.bin > os.img
qemu-system-i386 -drive format=raw,file=os.img