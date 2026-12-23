package main

import (
    "bytes"
    "fmt"
    "math/rand"
    "sync"
    b "example.local/native/component"
)

func check[T comparable](got T, err error, want T) {
    if err != nil || got != want { panic(fmt.Sprintf("got %v,%v expected %v",got,err,want)) }
}
func main() {
    a0,e:=b.BridgeValue(); check(a0,e,uint64(42))
    a1,e:=b.BridgeEqual(nil,nil); check(a1,e,uint8(1))
    a1,e=b.BridgeEqual([]byte{0,7},[]byte{0,7}); check(a1,e,uint8(1))
    a1,e=b.BridgeEqual([]byte{0,7},[]byte{0,8}); check(a1,e,uint8(0))
    a1,e=b.BridgeEqual([]byte{0,7},[]byte{0}); check(a1,e,uint8(0))
    i8,e:=b.BridgeEchoI8(-128); check(i8,e,int8(-128))
    i8,e=b.BridgeEchoI8(127); check(i8,e,int8(127))
    u8,e:=b.BridgeEchoU8(255); check(u8,e,uint8(255))
    i16,e:=b.BridgeEchoI16(-32768); check(i16,e,int16(-32768))
    i16,e=b.BridgeEchoI16(32767); check(i16,e,int16(32767))
    u16,e:=b.BridgeEchoU16(65535); check(u16,e,uint16(65535))
    i32,e:=b.BridgeEchoI32(-2147483648); check(i32,e,int32(-2147483648))
    i32,e=b.BridgeEchoI32(2147483647); check(i32,e,int32(2147483647))
    u32,e:=b.BridgeEchoU32(4294967295); check(u32,e,uint32(4294967295))
    i64,e:=b.BridgeEchoI64(-9223372036854775808); check(i64,e,int64(-9223372036854775808))
    i64,e=b.BridgeEchoI64(9223372036854775807); check(i64,e,int64(9223372036854775807))
    u64,e:=b.BridgeEchoU64(18446744073709551615); check(u64,e,uint64(18446744073709551615))
    x,e:=b.BridgeAdd(2,3); check(x,e,int64(5))
    x,e=b.BridgeAdd(-9223372036854775808,0); check(x,e,int64(-9223372036854775808))
    x,e=b.BridgeAdd(9223372036854775807,0); check(x,e,int64(9223372036854775807))
    x,e=b.BridgeDiv(9,2); check(x,e,int64(4))
    y,e:=b.BridgeCount(nil,0); check(y,e,uint64(0))
    y,e=b.BridgeCount([]byte{0,65,0,255},0); check(y,e,uint64(2))
    if _,e=b.BridgeDiv(5,0); e==nil { panic("expected trap") }
    x,e=b.BridgeAdd(2,4); check(x,e,int64(6))
    rng:=rand.New(rand.NewSource(54321))
    for i:=0;i<500;i++ {
        a:=make([]byte,i); rng.Read(a); n:=byte(rng.Intn(256))
        y,e=b.BridgeCount(a,n); check(y,e,uint64(bytes.Count(a,[]byte{n})))
    }
    var wg sync.WaitGroup
    for i:=0;i<4;i++ { wg.Add(1); go func(i int) {
        defer wg.Done()
        for j:=0;j<100;j++ {
            y,e:=b.BridgeCount([]byte{97,0,97},97); check(y,e,uint64(2))
            if _,e=b.BridgeDiv(5,0); e==nil { panic("expected trap") }
            x,e:=b.BridgeAdd(int64(i),1); check(x,e,int64(i+1))
        }
    }(i) }
    wg.Wait()
    fmt.Println("Go: 500 differential byte-count cases + 400 concurrent byte/maths/trap cycles + boundary cases PASS")
}
