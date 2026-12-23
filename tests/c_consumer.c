#include "bloodbridge_shim.h"
#include <assert.h>
#include <stdio.h>
int main(void) {
    int64_t out=0;
    uint64_t count=99;
    uint8_t input[]={0, 1, 0, 255};
    assert(bb_bridge_add(2,3,&out)==0 && out==5);
    assert(bb_bridge_count(input,4,0,&count)==0 && count==2);
    assert(bb_bridge_count(NULL,0,0,&count)==0 && count==0);
    assert(bb_bridge_add(2,4,&out)==0 && out==6);
    out=123;
    assert(bb_bridge_div(5,0,&out)!=0 && out==123);
    assert(bb_bridge_add(1,2,&out)==0 && out==3);
    puts("C: six native calls, including documented trap and recovery PASS");
}
