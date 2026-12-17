#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>
int main(int c,char**v){size_t n=(size_t)(atof(v[1])*1073741824.0);
 char*p=mmap(0,n,PROT_READ|PROT_WRITE,MAP_ANON|MAP_PRIVATE,-1,0);if(p==MAP_FAILED){perror("mmap");return 1;}
 memset(p,1,n); if(mlock(p,n)){perror("mlock");return 2;}
 printf("wired %.1f GB\n",n/1073741824.0);fflush(stdout);for(;;)sleep(3600);}
