import numpy as np


def matmul(A, B):
    """Reference model: C = A x B, one MAC at a time."""
    M, K = A.shape                  # rows, columns of A
    K2, N = B.shape                 # rows, columns of B
    assert K == K2, "columns of A must equal rows of B"

    C = np.zeros((M, N), dtype=int)
    macs = 0
    for i in range(M):              # each row of A
        for j in range(N):          # each column of B
            total = 0
            for k in range(K):      # walk along the row and column
                total = total + A[i, k] * B[k, j]
                macs = macs + 1
            C[i, j] = total
    return C, macs


# ---------- Test 1: the example worked out on paper ----------
A = np.array([[1, 2],
              [3, 4]])
B = np.array([[5,  6],
              [7, -8]])

C, macs = matmul(A, B)
print(C)
print("MACs:", macs)
print("Matches NumPy:", np.array_equal(C, A @ B))
print("After ReLU:")
print(np.maximum(C, 0))

# ---------- Test 2: 1,000 random 4x4 matrices of 8-bit numbers ----------
rng = np.random.default_rng(2026)            

for t in range(1000):
    A = rng.integers(-128, 128, size=(4, 4))   
    B = rng.integers(-128, 128, size=(4, 4))
    C, macs = matmul(A, B)
    assert np.array_equal(C, A @ B), f"test {t} failed"

print("ALL PASS: 1000 random 4x4 tests,", macs, "MACs each")