const accountAliases = [
  {
    email: "lin.admin@imperiumcross.com",
    usernames: ["lin.admin", "lin@admin.com"],
  },
  {
    email: "milagros.recepcion@imperiumcross.com",
    usernames: ["milagros.recepcion", "milagros@recepcion.com"],
  },
  {
    email: "pedro.entrenador@imperiumcross.com",
    usernames: ["pedro.entrenador", "pedro@entrenador.com"],
  },
  {
    email: "melani@gmail.com",
    usernames: ["melani.cliente"],
  },
] as const;

export function resolveLoginEmail(input: string) {
  const normalized = input.trim().toLowerCase();
  return (
    accountAliases.find(
      (account) =>
        account.email === normalized ||
        account.usernames.some((username) => username === normalized),
    )?.email ?? normalized
  );
}
