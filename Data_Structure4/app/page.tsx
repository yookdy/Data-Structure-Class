import Link from "next/link";

export default function Home() {
  return (
    <main className="min-h-screen bg-zinc-900 px-5 py-10 text-zinc-100 sm:px-10">
      <section className="mx-auto w-full max-w-5xl rounded-sm bg-zinc-200 px-8 py-10 text-zinc-900 shadow-2xl sm:px-14 sm:py-12">
        <h1 className="text-2xl font-medium sm:text-4xl">
          doubly linked list, Circular linked list 예제
        </h1>

        <div className="mt-12 flex max-w-xs flex-col gap-8">
          <Link
            href="/singly"
            className="rounded-2xl bg-zinc-400 px-5 py-3 text-left text-2xl font-medium text-zinc-900 transition hover:bg-zinc-500"
          >
            singly linked list
          </Link>
          <Link
            href="/doubly"
            className="rounded-2xl bg-zinc-400 px-5 py-3 text-left text-2xl font-medium text-zinc-900 transition hover:bg-zinc-500"
          >
            Doubly linked list
          </Link>
          <Link
            href="/circular"
            className="rounded-2xl bg-zinc-400 px-5 py-3 text-left text-2xl font-medium text-zinc-900 transition hover:bg-zinc-500"
          >
            Circular linked list
          </Link>
        </div>

        <p className="mt-8 text-sm text-zinc-700">singly, doubly, circular 데모가 연결되어 있습니다.</p>
      </section>
    </main>
  );
}
