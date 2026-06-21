/************************************************
 * TEA - Tiny Encryption Algorithm
 * Windows CLI Utility
 * 
 * Based on the algorithm by David Wheeler and 
 * Roger Needham of the Cambridge Computer Laboratory
 * 
 * From "Applied Cryptography" by Bruce Schneier
 * 
 * Enhanced version with:
 * - File encryption/decryption
 * - CBC mode operation
 * - Password-based key derivation
 * - Command-line interface
 ************************************************/

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#ifdef _WIN32
#include <windows.h>
#include <conio.h>
#else
#include <termios.h>
#include <unistd.h>
#endif

#define BLOCK_SIZE 8  /* 64 bits = 8 bytes */
#define KEY_SIZE 16   /* 128 bits = 16 bytes */

/************************************************
 * Original TEA cipher functions
 ************************************************/

void encipher(unsigned long *const v, unsigned long *const w,
              const unsigned long *const k)
{
   register unsigned long y = v[0], z = v[1], sum = 0, delta = 0x9E3779B9,
                         a = k[0], b = k[1], c = k[2], d = k[3], n = 32;

   while(n-- > 0) {
      sum += delta;
      y += ((z<<4)+a) ^ (z+sum) ^ ((z>>5)+b);
      z += ((y<<4)+c) ^ (y+sum) ^ ((y>>5)+d);
   }

   w[0] = y; 
   w[1] = z;
}

void decipher(unsigned long *const v, unsigned long *const w,
              const unsigned long *const k)
{
   register unsigned long y = v[0], z = v[1], sum = 0xC6EF3720,
                         delta = 0x9E3779B9, a = k[0], b = k[1], 
                         c = k[2], d = k[3], n = 32;

   /* sum = delta<<5, in general sum = delta * n */

   while(n-- > 0) {
      z -= ((y<<4)+c) ^ (y+sum) ^ ((y>>5)+d);
      y -= ((z<<4)+a) ^ (z+sum) ^ ((z>>5)+b);
      sum -= delta;
   }
   
   w[0] = y; 
   w[1] = z;
}

/************************************************
 * Utility functions
 ************************************************/

/* Simple hash function for password-based key derivation */
void derive_key_from_password(const char *password, unsigned long *key)
{
    unsigned long hash[4] = {0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476};
    size_t len = strlen(password);
    size_t i, j;
    
    /* Simple mixing function */
    for (i = 0; i < len; i++) {
        for (j = 0; j < 4; j++) {
            hash[j] = ((hash[j] << 5) + hash[j]) + password[i];
            hash[j] ^= (hash[(j+1)%4] >> 3);
        }
    }
    
    /* Additional mixing rounds */
    for (i = 0; i < 1000; i++) {
        for (j = 0; j < 4; j++) {
            hash[j] = ((hash[j] << 7) ^ hash[(j+1)%4]) + (hash[(j+3)%4] >> 11);
        }
    }
    
    memcpy(key, hash, 16);
}

/* Generate random IV */
void generate_iv(unsigned char *iv)
{
    size_t i;
    srand((unsigned int)time(NULL));
    for (i = 0; i < BLOCK_SIZE; i++) {
        iv[i] = (unsigned char)(rand() % 256);
    }
}

/* XOR two blocks */
void xor_blocks(unsigned char *dst, const unsigned char *src, size_t len)
{
    size_t i;
    for (i = 0; i < len; i++) {
        dst[i] ^= src[i];
    }
}

/* Secure password input (hidden) */
int read_password(char *password, size_t max_len)
{
    size_t i = 0;
    int ch;
    
    printf("Enter password: ");
    fflush(stdout);
    
#ifdef _WIN32
    while (i < max_len - 1) {
        ch = _getch();
        if (ch == '\r' || ch == '\n') {
            break;
        } else if (ch == '\b' && i > 0) {
            i--;
            printf("\b \b");
        } else if (ch >= 32 && ch <= 126) {
            password[i++] = (char)ch;
            printf("*");
        }
    }
#else
    struct termios old_term, new_term;
    tcgetattr(STDIN_FILENO, &old_term);
    new_term = old_term;
    new_term.c_lflag &= ~(ECHO);
    tcsetattr(STDIN_FILENO, TCSANOW, &new_term);
    
    if (fgets(password, max_len, stdin) != NULL) {
        i = strlen(password);
        if (i > 0 && password[i-1] == '\n') {
            password[--i] = '\0';
        }
    }
    
    tcsetattr(STDIN_FILENO, TCSANOW, &old_term);
#endif
    
    password[i] = '\0';
    printf("\n");
    return (int)i;
}

/************************************************
 * File encryption/decryption with CBC mode
 ************************************************/

int encrypt_file(const char *input_file, const char *output_file, 
                 const unsigned long *key)
{
    FILE *fin, *fout;
    unsigned char block[BLOCK_SIZE];
    unsigned char iv[BLOCK_SIZE];
    unsigned char prev_cipher[BLOCK_SIZE];
    unsigned long v[2], w[2];
    size_t bytes_read;
    long file_size, padding;
    
    fin = fopen(input_file, "rb");
    if (!fin) {
        fprintf(stderr, "Error: Cannot open input file '%s'\n", input_file);
        return 1;
    }
    
    /* Get file size */
    fseek(fin, 0, SEEK_END);
    file_size = ftell(fin);
    fseek(fin, 0, SEEK_SET);
    
    fout = fopen(output_file, "wb");
    if (!fout) {
        fprintf(stderr, "Error: Cannot create output file '%s'\n", output_file);
        fclose(fin);
        return 1;
    }
    
    /* Generate and write IV */
    generate_iv(iv);
    fwrite(iv, 1, BLOCK_SIZE, fout);
    memcpy(prev_cipher, iv, BLOCK_SIZE);
    
    /* Write original file size (for unpadding during decryption) */
    fwrite(&file_size, sizeof(long), 1, fout);
    
    printf("Encrypting '%s' -> '%s'\n", input_file, output_file);
    printf("File size: %ld bytes\n", file_size);
    
    /* Encrypt file in CBC mode */
    while ((bytes_read = fread(block, 1, BLOCK_SIZE, fin)) > 0) {
        if (bytes_read < BLOCK_SIZE) {
            /* Pad last block with PKCS#7 padding */
            padding = BLOCK_SIZE - bytes_read;
            memset(block + bytes_read, (int)padding, padding);
        }
        
        /* CBC: XOR with previous ciphertext */
        xor_blocks(block, prev_cipher, BLOCK_SIZE);
        
        /* Encrypt block */
        memcpy(v, block, BLOCK_SIZE);
        encipher(v, w, key);
        memcpy(block, w, BLOCK_SIZE);
        
        /* Write encrypted block */
        fwrite(block, 1, BLOCK_SIZE, fout);
        memcpy(prev_cipher, block, BLOCK_SIZE);
    }
    
    fclose(fin);
    fclose(fout);
    
    printf("Encryption complete!\n");
    return 0;
}

int decrypt_file(const char *input_file, const char *output_file, 
                 const unsigned long *key)
{
    FILE *fin, *fout;
    unsigned char block[BLOCK_SIZE];
    unsigned char iv[BLOCK_SIZE];
    unsigned char prev_cipher[BLOCK_SIZE];
    unsigned char temp_cipher[BLOCK_SIZE];
    unsigned long v[2], w[2];
    size_t bytes_read;
    long file_size, encrypted_size;
    int padding, i;
    int is_last_block = 0;
    
    fin = fopen(input_file, "rb");
    if (!fin) {
        fprintf(stderr, "Error: Cannot open input file '%s'\n", input_file);
        return 1;
    }
    
    /* Get encrypted file size */
    fseek(fin, 0, SEEK_END);
    encrypted_size = ftell(fin);
    fseek(fin, 0, SEEK_SET);
    
    if (encrypted_size < (long)(BLOCK_SIZE + sizeof(long))) {
        fprintf(stderr, "Error: File is too small to be a valid encrypted file\n");
        fclose(fin);
        return 1;
    }
    
    fout = fopen(output_file, "wb");
    if (!fout) {
        fprintf(stderr, "Error: Cannot create output file '%s'\n", output_file);
        fclose(fin);
        return 1;
    }
    
    /* Read IV */
    fread(iv, 1, BLOCK_SIZE, fin);
    memcpy(prev_cipher, iv, BLOCK_SIZE);
    
    /* Read original file size */
    fread(&file_size, sizeof(long), 1, fin);
    
    printf("Decrypting '%s' -> '%s'\n", input_file, output_file);
    printf("Original file size: %ld bytes\n", file_size);
    
    /* Decrypt file in CBC mode */
    while ((bytes_read = fread(block, 1, BLOCK_SIZE, fin)) > 0) {
        if (bytes_read != BLOCK_SIZE) {
            fprintf(stderr, "Error: Invalid encrypted file format\n");
            fclose(fin);
            fclose(fout);
            return 1;
        }
        
        /* Check if this is the last block */
        is_last_block = (ftell(fin) == encrypted_size);
        
        /* Save ciphertext for CBC */
        memcpy(temp_cipher, block, BLOCK_SIZE);
        
        /* Decrypt block */
        memcpy(v, block, BLOCK_SIZE);
        decipher(v, w, key);
        memcpy(block, w, BLOCK_SIZE);
        
        /* CBC: XOR with previous ciphertext */
        xor_blocks(block, prev_cipher, BLOCK_SIZE);
        
        /* Handle last block (remove padding) */
        if (is_last_block) {
            padding = block[BLOCK_SIZE - 1];
            if (padding > 0 && padding <= BLOCK_SIZE) {
                /* Verify padding */
                for (i = BLOCK_SIZE - padding; i < BLOCK_SIZE; i++) {
                    if (block[i] != padding) {
                        fprintf(stderr, "Error: Invalid padding or wrong password\n");
                        fclose(fin);
                        fclose(fout);
                        return 1;
                    }
                }
                fwrite(block, 1, BLOCK_SIZE - padding, fout);
            } else {
                fwrite(block, 1, BLOCK_SIZE, fout);
            }
        } else {
            fwrite(block, 1, BLOCK_SIZE, fout);
        }
        
        memcpy(prev_cipher, temp_cipher, BLOCK_SIZE);
    }
    
    fclose(fin);
    fclose(fout);
    
    printf("Decryption complete!\n");
    return 0;
}

/************************************************
 * Main program
 ************************************************/

void print_usage(const char *program_name)
{
    printf("\nTEA - Tiny Encryption Algorithm CLI Utility\n");
    printf("Based on Bruce Schneier's \"Applied Cryptography\"\n\n");
    printf("Usage:\n");
    printf("  %s -e <input_file> <output_file>    Encrypt file\n", program_name);
    printf("  %s -d <input_file> <output_file>    Decrypt file\n", program_name);
    printf("\nOptions:\n");
    printf("  -e    Encrypt mode\n");
    printf("  -d    Decrypt mode\n");
    printf("\nExample:\n");
    printf("  %s -e document.txt document.tea\n", program_name);
    printf("  %s -d document.tea document_decrypted.txt\n", program_name);
    printf("\n");
}

int main(int argc, char *argv[])
{
    char password[256];
    unsigned long key[4];
    int encrypt_mode = -1;
    
    printf("========================================\n");
    printf("  TEA Encryption Utility v1.0\n");
    printf("  Tiny Encryption Algorithm\n");
    printf("========================================\n\n");
    
    if (argc != 4) {
        print_usage(argv[0]);
        return 1;
    }
    
    /* Parse command line arguments */
    if (strcmp(argv[1], "-e") == 0) {
        encrypt_mode = 1;
    } else if (strcmp(argv[1], "-d") == 0) {
        encrypt_mode = 0;
    } else {
        fprintf(stderr, "Error: Invalid option '%s'\n", argv[1]);
        print_usage(argv[0]);
        return 1;
    }
    
    /* Read password */
    if (read_password(password, sizeof(password)) == 0) {
        fprintf(stderr, "Error: Password cannot be empty\n");
        return 1;
    }
    
    /* Derive encryption key from password */
    derive_key_from_password(password, key);
    
    /* Clear password from memory */
    memset(password, 0, sizeof(password));
    
    printf("\n");
    
    /* Encrypt or decrypt */
    if (encrypt_mode) {
        return encrypt_file(argv[2], argv[3], key);
    } else {
        return decrypt_file(argv[2], argv[3], key);
    }
}
