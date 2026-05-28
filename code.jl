# direct_coupled_thle.jl
# using QuantumCumulants, ModelingToolkit, OrdinaryDiffEq, LinearAlgebra

# # 1. Define Hilbert space and operators
# h = FockSpace(:q)
# b = Destroy(h, :b)  # bosonic mode representing the qubit

# # 2. Declare symbolic parameters
# @cnumbers Δ_q U ΩL ΓL ΓR
# #   Δ_q = ω_q - ω_p (detuning)
# #   U   = on‑site nonlinearity
# #   ΩL  = drive from left bath (Rabi frequency)
# #   ΓL/ΓR = left/right decay rates

# # 3. Build a simplified Hamiltonian (rotating frame + drive)
# H = Δ_q*b'*b + (U/2)*b'*b'*b*b + ΩL*(b + b')

# # 4. Define collapse operators (left and right baths)
# J     = [b, b]      # coupling of mode 'b' to left and right baths
# rates = [ΓL, ΓR]

# # 5. Specify operator moments up to 2 excitations (m = 2)
# ops = [
#     b,                 # S01  = ⟨b⟩
#     b*b,               # S02  = ⟨b²⟩
#     b',                # S10  = ⟨b†⟩
#     b'*b,              # S11  = ⟨b† b⟩
#     b'*b*b,            # S12  = ⟨b† b²⟩
#     b*b'*b',           # conj of S12
#     b'*b'*b,           # S21  = ⟨b†² b⟩
#     b'*b'*b*b,         # S22  = ⟨b†² b²⟩
#     b*b'*b'*b,         # extra for closure
#     b*b'*b'*b*b        # extra for closure
# ]

# # 6. Derive the THLE (2nd‑order cumulant expansion) equations
# eqs = meanfield(ops, H, J; rates = rates, order = 2)

# # 7. Print the first equation to confirm it matches Eq. (13)
# println("Equation for d⟨b⟩/dt:")
# println(eqs[1])
# println()

# # 8. Convert to an ODE system and solve for steady state
# @named sys = ODESystem(eqs)

# # Parameter values & initial conditions
# p  = (Δ_q => 0.0, U => 1.05, ΩL => 0.01, ΓL => 0.02, ΓR => 0.02)
# u0 = zeros(ComplexF64, length(ops))  # initial zero for each moment

# prob = ODEProblem(sys, u0, (0.0, 200.0), p)
# sol  = solve(prob, Tsit5())

# # 9. Extract steady‑state values from the final state vector
# u_final = sol.u[end]   # vector of all ⟨operators⟩ at t = 200

# S01_ss = u_final[1]    # ⟨b⟩ steady state
# S11_ss = u_final[4]    # ⟨b† b⟩ steady state

# # 10. Print results
# println("Steady‑state results:")
# println("⟨b⟩       = ", S01_ss)
# println("⟨b†b⟩     = ", S11_ss)
# println("|⟨b⟩|²     = ", abs2(S01_ss))

# # direct_coupled_eqb.jl
# using QuantumCumulants, ModelingToolkit, Latexify

# # 1. Define Hilbert space and operator
# h = FockSpace(:q)
# b = Destroy(h, :b)  # bosonic mode

# # 2. Declare symbolic parameters (no numerical values yet)
# @cnumbers Δ_q U ΩL ΓL ΓR

# # 3. Define Hamiltonian: H = Δ_q b†b + (U/2) b†²b² + ΩL(b + b†)
# H = Δ_q * b' * b + (U / 2) * b' * b' * b * b + ΩL * (b + b')

# # 4. Define Lindblad collapse operators (left and right baths)
# J = [b, b]          # both baths couple to same bosonic operator
# rates = [ΓL, ΓR]    # decay rates

# # 5. Define operator set up to second order
# ops = [
#     b,              # ⟨b⟩
#     b',             # ⟨b†⟩
#     b'*b,           # ⟨b†b⟩
#     b'*b*b,         # ⟨b† b²⟩
#     b*b'*b',        # Hermitian conjugate of ⟨b† b²⟩
#     b'*b'*b*b       # ⟨b†² b²⟩ (optional higher-order)
# ]

# # 6. Derive THLE equations up to 2nd order cumulants
# eqs = meanfield(ops, H, J; rates = rates, order = 2)

# # 7. Find the equation for d⟨b⟩/dt (matches Eq. 13 from paper)
# eq_b = eqs[1]  # since ops[1] = b => ⟨b⟩

# # 8. Print the equation symbolically and as LaTeX
# println("\n🧠 Symbolic Equation of Motion for ⟨b⟩ (matches Eq. 13 in Tiwari et al.):\n")
# display(eq_b)

# println("\n📄 LaTeX version:\n")
# println(latexify(eq_b))
# derive_eq14.jl
# using QuantumCumulants, ModelingToolkit, Latexify

# # Step 1: Define Fock space and operator
# h = FockSpace(:q)
# b = Destroy(h, :b)

# # Step 2: Define symbolic parameters
# @cnumbers Δ_q U ΩL ΓL ΓR

# # Step 3: Define the Hamiltonian (rotating frame + Kerr + drive)
# H = Δ_q * b' * b + (U / 2) * b' * b' * b * b + ΩL * (b + b')

# # Step 4: Define Lindblad (dissipative) couplings to baths
# J = [b, b]
# rates = [ΓL, ΓR]

# # Step 5: Define relevant operators to track
# ops = [
#     b,            # ⟨b⟩
#     b',           # ⟨b†⟩
#     b' * b        # ⟨b† b⟩  <-- this is what we want for Eq. 14
# ]

# # Step 6: Derive Heisenberg-Langevin equations up to 2nd order
# eqs = meanfield(ops, H, J; rates = rates, order = 2)

# # Step 7: Extract the equation for ⟨b† b⟩ (3rd in the list)
# eq_bdb = eqs[3]

# # Step 8: Print the equation
# println("\n🧠 Equation of Motion for ⟨b† b⟩ (matches Eq. 14):\n")
# display(eq_bdb)

# # Step 9: LaTeX version
# println("\n📄 LaTeX form:\n")
# println(latexify(eq_bdb))


# direct_coupled_thle_eqs_plain.jl
using QuantumCumulants, ModelingToolkit, OrdinaryDiffEq, LinearAlgebra

# 1. Define Hilbert space and operators
h  = FockSpace(:q)
b  = Destroy(h, :b)

# 2. Declare symbolic parameters
@cnumbers Δ_q U ΩL ΓL ΓR

# 3. Build Hamiltonian
H = Δ_q*b'*b + (U/2)*b'*b'*b*b + ΩL*(b + b')

# 4. Collapse operators
J     = [b, b]
rates = [ΓL, ΓR]

# 5. Operator basis (m = 2 truncation)
ops = [
  b, b*b, b', b'*b, b'*b*b,
  b*b'*b', b'*b'*b, b'*b'*b*b,
  b*b'*b'*b, b*b'*b'*b*b
]

# 6. Derive the THLE (2nd‑order cumulant expansion) equations
eqs = meanfield(ops, H, J; rates=rates, order=2)

# 7. Print Equations (13)–(17) in plain form
println("Equations (13)–(17) of the THLE system:")
for i in 1:5
    println("Eq. $(12 + i):")
    println(eqs[i])
    println()
end
