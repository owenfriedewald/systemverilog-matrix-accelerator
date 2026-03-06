#include <array>
#include <cstdint>
#include <iostream>

class MatrixMulAccelMock {
public:
    static constexpr uint32_t REG_START  = 0x00;
    static constexpr uint32_t REG_STATUS = 0x04;
    static constexpr uint32_t START_BIT  = 0x1;
    static constexpr uint32_t DONE_BIT   = 0x1;

    static constexpr int N = 2;
    using Matrix = std::array<std::array<int32_t, N>, N>;

    void writeMatrixA(const Matrix &a) { a_ = a; }
    void writeMatrixB(const Matrix &b) { b_ = b; }

    void writeReg(uint32_t addr, uint32_t value) {
        if (addr == REG_START && (value & START_BIT)) {
            done_ = false;
            runCompute();
            done_ = true;
        }
    }

    uint32_t readReg(uint32_t addr) const {
        if (addr == REG_STATUS) {
            return done_ ? DONE_BIT : 0u;
        }
        return 0u;
    }

    Matrix readMatrixC() const { return c_; }

private:
    void runCompute() {
        for (int r = 0; r < N; ++r) {
            for (int c = 0; c < N; ++c) {
                int32_t acc = 0;
                for (int k = 0; k < N; ++k) {
                    acc += a_[r][k] * b_[k][c];
                }
                c_[r][c] = acc;
            }
        }
    }

    Matrix a_{};
    Matrix b_{};
    Matrix c_{};
    bool done_ = true;
};

static MatrixMulAccelMock::Matrix matmulSW(const MatrixMulAccelMock::Matrix &a,
                                           const MatrixMulAccelMock::Matrix &b) {
    MatrixMulAccelMock::Matrix c{};
    for (int r = 0; r < MatrixMulAccelMock::N; ++r) {
        for (int col = 0; col < MatrixMulAccelMock::N; ++col) {
            int32_t acc = 0;
            for (int k = 0; k < MatrixMulAccelMock::N; ++k) {
                acc += a[r][k] * b[k][col];
            }
            c[r][col] = acc;
        }
    }
    return c;
}

int main() {
    MatrixMulAccelMock::Matrix a{{{{1, 2}}, {{3, 4}}}};
    MatrixMulAccelMock::Matrix b{{{{5, 6}}, {{7, 8}}}};

    auto sw_ref = matmulSW(a, b);

    MatrixMulAccelMock accel;
    accel.writeMatrixA(a);
    accel.writeMatrixB(b);

    accel.writeReg(MatrixMulAccelMock::REG_START, MatrixMulAccelMock::START_BIT);

    int timeout = 100;
    while (((accel.readReg(MatrixMulAccelMock::REG_STATUS) & MatrixMulAccelMock::DONE_BIT) == 0u) && timeout > 0) {
        --timeout;
    }

    if (timeout == 0) {
        std::cerr << "FAIL: timeout waiting for accelerator DONE\n";
        return 1;
    }

    auto hw_out = accel.readMatrixC();

    bool pass = true;
    for (int r = 0; r < MatrixMulAccelMock::N; ++r) {
        for (int c = 0; c < MatrixMulAccelMock::N; ++c) {
            if (hw_out[r][c] != sw_ref[r][c]) {
                pass = false;
            }
        }
    }

    std::cout << "SW reference: [[" << sw_ref[0][0] << ", " << sw_ref[0][1] << "], ["
              << sw_ref[1][0] << ", " << sw_ref[1][1] << "]]\n";
    std::cout << "Driver readback: [[" << hw_out[0][0] << ", " << hw_out[0][1] << "], ["
              << hw_out[1][0] << ", " << hw_out[1][1] << "]]\n";

    if (pass) {
        std::cout << "PASS\n";
        return 0;
    }

    std::cout << "FAIL\n";
    return 1;
}
