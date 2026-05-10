import math


def extended_gcd(a, b):
    if a == 0:
        return b, 0, 1
    d, x1, y1 = extended_gcd(b % a, a)
    x = y1 - (b // a) * x1
    y = x1
    return d, x, y


def mod_inverse(a, m):
    d, x, y = extended_gcd(a, m)
    if d != 1:
        return None
    return x % m


def solve_linear_congruence(a, b, m):
    # ax = b (mod m)
    d, x0, y0 = extended_gcd(a, m)
    if b % d != 0:
        return []

    # Particular solution
    x_part = (x0 * (b // d)) % (m // d)

    # General solutions: x = x_part + k * (m/d)
    solutions = []
    step = m // d
    for k in range(d):
        solutions.append((x_part + k * step) % m)
    return sorted(solutions)


def solve_crt(congruences):
    # congruences is a list of (a, b, m) for ax = b (mod m)
    # First, simplify each to x = b' (mod m')

    simplified = []
    for a, b, m in congruences:
        # ax = b (mod m) -> (a/d)x = (b/d) (mod m/d)
        d = math.gcd(a, m)
        if b % d != 0:
            return None  # No solution
        a //= d
        b //= d
        m //= d

        inv = mod_inverse(a, m)
        if inv is None:
            return None

        b = (b * inv) % m
        simplified.append((b, m))

    # Now we have terms x = a_i (mod m_i)
    # x = a1 (mod m1)
    # x = a2 (mod m2)
    # ...

    # Solve iteratively
    current_a, current_m = simplified[0]

    for next_a, next_m in simplified[1:]:
        # x = current_a (mod current_m)
        # x = next_a (mod next_m)
        # current_a + k * current_m = next_a (mod next_m)
        # k * current_m = next_a - current_a (mod next_m)

        rhs = (next_a - current_a) % next_m

        # solve for k
        d, k_sol, _ = extended_gcd(current_m, next_m)
        if rhs % d != 0:
            return None

        # Particular k
        # current_m/d * k = rhs/d (mod next_m/d)

        mod_step = next_m // d
        inv = mod_inverse(current_m // d, mod_step)
        k = (inv * (rhs // d)) % mod_step

        # New x
        new_x = current_a + k * current_m
        new_m = (current_m * next_m) // d

        current_a = new_x
        current_m = new_m

    return current_a, current_m


def get_order(a, m):
    if math.gcd(a, m) != 1:
        return None
    for k in range(1, m):
        if pow(a, k, m) == 1:
            return k
    return None


def main():
    print("--- 1. 5x = 1 (mod 11) ---")
    print(solve_linear_congruence(5, 1, 11))

    print("\n--- 2. 10x = 12 (mod 23) ---")
    print(solve_linear_congruence(10, 12, 23))

    print("\n--- 3. 38x = 24 (mod 52) ---")
    print(solve_linear_congruence(38, 24, 52))

    print("\n--- 4. 21x = 5 (mod 39) ---")
    print(solve_linear_congruence(21, 5, 39))

    print("\n--- 5. 21x = 42 (mod 140) ---")
    print(solve_linear_congruence(21, 42, 140))

    print("\n--- 6. CRT: x=1(3), x=2(7), x=3(11) ---")
    print(solve_crt([(1, 1, 3), (1, 2, 7), (1, 3, 11)]))

    print("\n--- 7. CRT: x=2(3), x=3(7), x=4(11) ---")
    print(solve_crt([(1, 2, 3), (1, 3, 7), (1, 4, 11)]))

    print("\n--- 8. System: 3x=2(5), 5x=3(7) ---")
    print(solve_crt([(3, 2, 5), (5, 3, 7)]))

    print("\n--- 9. System: 10x=6(12), 7x=1(11) ---")
    print(solve_crt([(10, 6, 12), (7, 1, 11)]))

    print("\n--- 10. Z_11 tables ---")
    print("Addition:")
    print("   " + " ".join(f"{j:2}" for j in range(11)))
    for i in range(11):
        row = [f"{(i + j) % 11:2}" for j in range(11)]
        print(f"{i:2} " + " ".join(row))
    print("Multiplication:")
    print("   " + " ".join(f"{j:2}" for j in range(11)))
    for i in range(11):
        row = [f"{(i * j) % 11:2}" for j in range(11)]
        print(f"{i:2} " + " ".join(row))

    print("\n--- 11. Z_11* Orders ---")
    # Non-zero elements: 1..10
    orders = {}
    for i in range(1, 11):
        o = get_order(i, 11)
        orders[i] = o
        print(f"Element {i}: Order {o}")

    # Find primitive root (order = p-1 = 10)
    primitive_root = None
    for i in range(1, 11):
        if orders[i] == 10:
            primitive_root = i
            break
    print(f"Chosen Primitive Root alpha: {primitive_root}")

    print("\n--- 12. alpha^x mod 11 ---")
    if primitive_root:
        for x in range(1, 12):
            y = pow(primitive_root, x, 11)
            print(f"{primitive_root}^{x} = {y}")

    print("\n--- 13. Z_21* Inverses ---")
    # Reduced residue system of 21
    rrs_21 = [x for x in range(1, 21) if math.gcd(x, 21) == 1]
    print(f"Elements: {rrs_21}")
    for x in rrs_21:
        inv = mod_inverse(x, 21)
        print(f"Inv({x}) = {inv}")

    print("\n--- 14. |Z_512*| ---")
    # phi(512) = 512 * (1 - 1/2) = 256. 512 = 2^9.
    print(f"phi(512) = {512 // 2}")

    print("\n--- 15. phi(600) ---")

    # 600 = 6 * 100 = 2*3 * 10^2 = 2*3 * 2^2 * 5^2 = 2^3 * 3^1 * 5^2
    # phi(600) = 600 * (1/2) * (2/3) * (4/5) = 600 * 8 / 30 = 20 * 8 = 160
    # Let's verify code-side
    def phi(n):
        result = n
        p = 2
        while p * p <= n:
            if n % p == 0:
                while n % p == 0:
                    n //= p
                result -= result // p
            p += 1
        if n > 1:
            result -= result // n
        return result

    print(f"phi(600) = {phi(600)}")

    print("\n--- 16. 7^322 mod 600 ---")
    print(pow(7, 322, 600))

    print("\n--- 17. 7^159 mod 600 ---")
    print(pow(7, 159, 600))
    # Note: gcd(7, 600) = 1. phi(600)=160.
    # 322 mod 160 = 2. 7^322 = 7^2 = 49.
    # 159 = 160 - 1 = -1. 7^159 = 7^(-1) mod 600.

    print("\n--- 18. x^2 = 10 (mod 13) ---")
    # Brute force
    sols = []
    for x in range(13):
        if (x * x) % 13 == 10:
            sols.append(x)
    print(sols)

    print("\n--- 19. x^2 = 7 (mod 11) ---")
    sols = []
    for x in range(11):
        if (x * x) % 11 == 7:
            sols.append(x)
    print(sols)

    print("\n--- 20. x^2 = 1 (mod 221) ---")
    # 221 = 13 * 17
    # x^2 = 1 (13) -> x = 1, 12
    # x^2 = 1 (17) -> x = 1, 16
    # CRT combinations: (1,1), (1,16), (12,1), (12,16)
    sols = []
    for x in range(221):
        if (x * x) % 221 == 1:
            sols.append(x)
    print(sols)


if __name__ == "__main__":
    main()
