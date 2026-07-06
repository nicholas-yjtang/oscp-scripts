#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main  (int argc, char *argv[]) {
    int i;
#ifdef ACCEPT_ARGS
    #ifdef SETUID
    setuid(0);
    setgid(0);
    #endif
    if (argc > 1) {
        i = system(argv[1]);
    }
    else {
        i = system("{command}");
    }
#else
    #ifdef SETUID
    setuid(0);
    setgid(0);
    #endif
    i = system("{command}");
#endif
    return 0;
}