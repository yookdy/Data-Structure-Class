"use client";

import Link from "next/link";
import { useState } from "react";

type PlayerNode = {
  id: number;
  songTitle: string;
  artist: string;
  duration: string;
};

const SONG_POOL = [
  { title: "APT.", artist: "ROSÉ, Bruno Mars", duration: "2:49" },
  { title: "Supernova", artist: "aespa", duration: "2:58" },
  { title: "Whiplash", artist: "aespa", duration: "3:03" },
  { title: "How Sweet", artist: "NewJeans", duration: "3:39" },
  { title: "Magnetic", artist: "ILLIT", duration: "2:40" },
  { title: "HEYA", artist: "IVE", duration: "3:15" },
  { title: "Armageddon", artist: "aespa", duration: "3:17" },
  { title: "LOVE, MONEY, FAME", artist: "SEVENTEEN", duration: "3:08" },
  { title: "Mantra", artist: "JENNIE", duration: "2:33" },
];

const pickSongs = (count: number) => {
  const shuffled = [...SONG_POOL].sort(() => Math.random() - 0.5);
  return shuffled.slice(0, count);
};

const pickSongForInsert = (usedTitles: string[]) => {
  const candidates = SONG_POOL.filter((song) => !usedTitles.includes(song.title));
  const pool = candidates.length > 0 ? candidates : SONG_POOL;
  return pool[Math.floor(Math.random() * pool.length)];
};

export default function CircularPage() {
  const [step, setStep] = useState<"select" | "view">("select");
  const [selectedCount, setSelectedCount] = useState(3);
  const [players, setPlayers] = useState<PlayerNode[]>([]);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [nextPlayerId, setNextPlayerId] = useState(1);

  const startGame = () => {
    const pickedSongs = pickSongs(selectedCount);
    const createdPlayers = Array.from({ length: selectedCount }, (_, index) => ({
      id: index + 1,
      songTitle: pickedSongs[index]?.title ?? `노래 ${index + 1}`,
      artist: pickedSongs[index]?.artist ?? "Unknown Artist",
      duration: pickedSongs[index]?.duration ?? "3:00",
    }));

    setPlayers(createdPlayers);
    setCurrentIndex(0);
    setNextPlayerId(selectedCount + 1);
    setStep("view");
  };

  const current = players[currentIndex];
  const diagramSize = 440;
  const center = diagramSize / 2;
  const radius = 150;
  const nodePositions = players.map((_, index) => {
    const angle = (2 * Math.PI * index) / Math.max(players.length, 1) - Math.PI / 2;
    return {
      x: center + radius * Math.cos(angle),
      y: center + radius * Math.sin(angle),
    };
  });

  const nextTurn = () => {
    if (players.length === 0) {
      return;
    }
    setCurrentIndex((prev) => (prev + 1) % players.length);
  };

  const insertPlayerBetweenTurns = () => {
    if (players.length === 0) {
      return;
    }

    const insertIndex = (currentIndex + 1) % players.length;
    const pickedSong = pickSongForInsert(players.map((player) => player.songTitle));
    const newPlayer: PlayerNode = {
      id: nextPlayerId,
      songTitle: pickedSong.title,
      artist: pickedSong.artist,
      duration: pickedSong.duration,
    };

    const updated = [
      ...players.slice(0, insertIndex),
      newPlayer,
      ...players.slice(insertIndex),
    ];

    setPlayers(updated);
    setCurrentIndex(insertIndex);
    setNextPlayerId((prev) => prev + 1);
  };

  const deleteCurrentSong = () => {
    if (players.length === 0 || currentIndex < 0) {
      return;
    }

    const updated = players.filter((_, index) => index !== currentIndex);
    setPlayers(updated);

    if (updated.length === 0) {
      setCurrentIndex(-1);
      return;
    }

    // 현재 곡 삭제 후에는 원형 구조 기준으로 다음 인덱스로 이동합니다.
    const nextIndex = currentIndex >= updated.length ? 0 : currentIndex;
    setCurrentIndex(nextIndex);
  };

  if (step === "select") {
    return (
      <main className="min-h-screen bg-zinc-900 px-5 py-10 text-zinc-100 sm:px-10">
        <section className="mx-auto w-full max-w-4xl rounded-sm bg-zinc-200 px-8 py-10 text-zinc-900 shadow-2xl sm:px-12 sm:py-12">
          <div className="mb-6">
            <Link
              href="/"
              className="rounded-lg border border-zinc-700 px-3 py-1 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300"
            >
              ← 처음 화면
            </Link>
          </div>

          <h1 className="text-3xl font-semibold sm:text-5xl">Circular linked list</h1>
          <p className="mt-2 text-base sm:text-xl">노래 재생 순환 예시</p>

          <div className="mt-10 rounded-2xl border border-zinc-500 bg-zinc-100 p-6">
            <p className="text-lg font-semibold">플레이리스트 노래 수를 선택하세요</p>

            <div className="mt-4 flex flex-wrap gap-3">
              {[2, 3, 4, 5, 6].map((count) => (
                <button
                  key={count}
                  type="button"
                  onClick={() => setSelectedCount(count)}
                  className={`rounded-xl border px-5 py-2 text-base font-semibold transition ${
                    selectedCount === count
                      ? "border-zinc-900 bg-zinc-900 text-zinc-100"
                      : "border-zinc-500 bg-zinc-200 text-zinc-800 hover:bg-zinc-300"
                  }`}
                >
                  {count}명
                </button>
              ))}
            </div>

            <button
              type="button"
              onClick={startGame}
              className="mt-6 rounded-xl bg-zinc-800 px-6 py-3 text-sm font-semibold text-zinc-100 transition hover:bg-zinc-700"
            >
              다음 화면으로 이동
            </button>
          </div>
        </section>
      </main>
    );
  }

  return (
    <main className="min-h-screen bg-zinc-800 px-5 py-10 text-zinc-100 sm:px-10">
      <section className="mx-auto w-full max-w-6xl rounded-sm bg-zinc-200 px-6 py-8 text-zinc-900 shadow-2xl sm:px-12 sm:py-10">
        <div className="mb-3 flex flex-wrap items-center justify-between gap-3">
          <Link
            href="/"
            className="rounded-lg border border-zinc-700 px-3 py-1 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300"
          >
            ← 처음 화면
          </Link>
          <button
            type="button"
            onClick={() => setStep("select")}
            className="rounded-lg border border-zinc-700 px-3 py-1 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300"
          >
            인원 다시 선택
          </button>
        </div>

        <h1 className="text-2xl font-semibold sm:text-5xl">Circular linked list</h1>
        <p className="mt-1 text-lg sm:text-4xl">플레이리스트 순환 재생</p>

        <div className="mt-8 rounded-[2.2rem] bg-zinc-500">
          <div className="grid min-h-64 grid-cols-[1fr_86px] overflow-hidden rounded-[2.2rem] sm:min-h-72 sm:grid-cols-[1fr_140px]">
            <div className="px-8 py-8 text-zinc-100 sm:px-12 sm:py-10">
              {current ? (
                <div className="space-y-1 text-3xl leading-tight sm:text-5xl">
                  <p>{current.songTitle}</p>
                  <p>가수: {current.artist}</p>
                  <p>재생 시간: {current.duration}</p>
                </div>
              ) : (
                <p className="text-2xl sm:text-4xl">표시할 인원이 없습니다.</p>
              )}
            </div>
            <div className="border-l-4 border-zinc-200" />
          </div>
        </div>

        <p className="mt-3 text-center text-4xl font-medium sm:text-5xl">
          {current ? `노드${current.id}` : "노드 없음"}
        </p>

        <div className="mt-5 rounded-xl border border-zinc-500 bg-zinc-100 p-3">
          <p className="mb-2 text-sm font-semibold text-zinc-800">원형 연결 구조 (시계 방향 턴 진행)</p>
          <div className="overflow-x-auto">
            <div className="relative mx-auto min-w-[440px]" style={{ width: diagramSize, height: diagramSize }}>
              <svg width={diagramSize} height={diagramSize} className="absolute inset-0">
                <defs>
                  <marker
                    id="arrowhead"
                    markerWidth="8"
                    markerHeight="6"
                    refX="8"
                    refY="3"
                    orient="auto"
                  >
                    <path d="M0,0 L8,3 L0,6 Z" fill="#52525b" />
                  </marker>
                </defs>
                {nodePositions.map((start, index) => {
                  const next = nodePositions[(index + 1) % nodePositions.length];
                  if (!next) {
                    return null;
                  }

                  const dx = next.x - start.x;
                  const dy = next.y - start.y;
                  const length = Math.hypot(dx, dy) || 1;
                  const ux = dx / length;
                  const uy = dy / length;
                  const nodePadding = 40;

                  return (
                    <line
                      key={`edge-${index}`}
                      x1={start.x + ux * nodePadding}
                      y1={start.y + uy * nodePadding}
                      x2={next.x - ux * nodePadding}
                      y2={next.y - uy * nodePadding}
                      stroke="#71717a"
                      strokeWidth="2"
                      markerEnd="url(#arrowhead)"
                    />
                  );
                })}
              </svg>

              {players.map((player, index) => {
                const position = nodePositions[index];
                return (
                  <button
                    key={player.id}
                    type="button"
                    onClick={() => setCurrentIndex(index)}
                    style={{ left: position.x, top: position.y }}
                    className={`absolute -translate-x-1/2 -translate-y-1/2 rounded-xl border px-4 py-2 text-sm font-semibold shadow-sm transition ${
                      index === currentIndex
                        ? "border-zinc-900 bg-zinc-900 text-zinc-100"
                        : "border-zinc-500 bg-zinc-200 text-zinc-800 hover:bg-zinc-300"
                    }`}
                  >
                    노드{player.id}
                  </button>
                );
              })}
            </div>
          </div>
          <p className="mt-2 text-sm text-zinc-700">
            마지막 노래 다음 화살표가 다시 첫 노래로 연결되어 재생이 순환합니다.
          </p>
          <div className="mt-3 flex flex-wrap gap-2">
            {players.map((player, index) => (
              <button
                key={`chip-${player.id}`}
                type="button"
                onClick={() => setCurrentIndex(index)}
                className={`rounded-lg border px-3 py-1 text-xs font-semibold ${
                  index === currentIndex
                    ? "border-zinc-900 bg-zinc-900 text-zinc-100"
                    : "border-zinc-500 bg-zinc-200 text-zinc-800"
                }`}
              >
                노드{player.id}
              </button>
            ))}
          </div>
        </div>

        <div className="mt-4">
          <div className="flex flex-wrap gap-3">
            <button
              type="button"
              onClick={nextTurn}
              className="rounded-lg bg-zinc-800 px-4 py-3 text-sm font-semibold text-zinc-100 transition hover:bg-zinc-700"
            >
              다음 곡 재생
            </button>
            <button
              type="button"
              onClick={insertPlayerBetweenTurns}
              className="rounded-lg border border-zinc-700 px-4 py-3 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300"
            >
              중간에 노래 추가 (현재 곡 뒤)
            </button>
            <button
              type="button"
              onClick={deleteCurrentSong}
              disabled={players.length === 0}
              className="rounded-lg border border-zinc-700 px-4 py-3 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300 disabled:cursor-not-allowed disabled:opacity-50"
            >
              현재 곡 삭제
            </button>
          </div>
        </div>
      </section>
    </main>
  );
}
