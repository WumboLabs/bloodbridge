import concurrent.futures
import random
import blood_component as b

def must_raise(exc, f, *args):
    try: f(*args)
    except exc: return
    raise AssertionError(f"Expected {exc.__name__}")

assert b.bridge_value()==42
assert b.bridge_equal(b"",b"")==1
assert b.bridge_equal(b"hello\x00",b"hello\x00")==1
assert b.bridge_equal(b"hello",b"hellx")==0
assert b.bridge_equal(b"hello",b"hell")==0
for bits in (8,16,32,64):
    for signed in (False,True):
        f=getattr(b,"bridge_echo_"+("i" if signed else "u")+str(bits))
        low = -(1 << (bits-1)) if signed else 0
        high = (1 << (bits-1 if signed else bits))-1
        for n in (low,0,high): assert f(n)==n
        must_raise(OverflowError,f,low-1)
        must_raise(OverflowError,f,high+1)
assert b.bridge_add(2,3)==5
assert b.bridge_add(-(2**63),0)==-(2**63)
assert b.bridge_add(2**63-1,0)==2**63-1
assert b.bridge_div(9,2)==4
assert b.bridge_count(b"",0)==0
assert b.bridge_count(b"\x00A\x00\xff",0)==2
assert b.bridge_count(bytes([255])*100,255)==100
must_raise(OverflowError,b.bridge_count,b"x",256)
must_raise(OverflowError,b.bridge_count,b"x",-1)
must_raise(OverflowError,b.bridge_add,2**63,0)
must_raise(TypeError,b.bridge_add,True,0)
must_raise(TypeError,b.bridge_count,bytearray(b"x"),120)
must_raise(b.BloodError,b.bridge_div,5,0)
assert b.bridge_add(2,4)==6
rng=random.Random(54321)
for i in range(500):
    sample=rng.randbytes(i)
    needle=rng.randrange(256)
    assert b.bridge_count(sample,needle)==sample.count(bytes([needle]))
def worker(i):
    for _ in range(100):
        assert b.bridge_count(b"a\x00a",97)==2
        must_raise(b.BloodError,b.bridge_div,5,0)
        assert b.bridge_add(i,1)==i+1
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
    list(pool.map(worker,range(4)))
print("Python: 500 differential byte-count cases + 400 threaded byte/maths/trap cycles + boundary/type cases PASS")
