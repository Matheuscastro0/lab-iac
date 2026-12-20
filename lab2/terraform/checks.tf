# Um check não bloqueia o apply: ele avisa quando uma regra do projeto é violada.
check "um_balanceador" {
  assert {
    condition     = length([for n in values(var.nodes) : n if n.role == "lb"]) == 1
    error_message = "O laboratório precisa de exatamente um balanceador (papel lb)."
  }
}