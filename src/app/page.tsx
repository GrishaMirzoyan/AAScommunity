export default function Home() {
  return (
    <main className="flex flex-1 flex-col items-center justify-center gap-6 px-6 py-24 text-center">
      <span aria-hidden className="text-5xl">
        🐧
      </span>
      <h1 className="text-3xl font-semibold tracking-tight sm:text-4xl">
        AAS Community
      </h1>
      <p className="max-w-md text-lg text-zinc-600 dark:text-zinc-400">
        Once a Penguin, Always a Penguin.
      </p>
      <p className="max-w-md text-sm text-zinc-500 dark:text-zinc-500">
        A private community for alumni, faculty, and staff of the
        Anglo-American School of Moscow. Sign-in arrives in the next milestone.
      </p>
    </main>
  );
}
