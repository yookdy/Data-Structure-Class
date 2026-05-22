"use client";

import Link from "next/link";
import { useState } from "react";

// 간단한 더블리 링크드 리스트 시뮬레이터
type DoublyNode = {
  id: number;
  text: string;
};

// 이 페이지는 웹브라우저의 뒤로가기, 앞으로 가기 기능을 시뮬레이트하는 더블리 링크드 리스트 구현입니다.
export default function DoublyPage() {
  const [nodes, setNodes] = useState<DoublyNode[]>([]);
  const [currentIndex, setCurrentIndex] = useState(-1);
  const [nextId, setNextId] = useState(1);
  const [editorText, setEditorText] = useState("");

  const currentNode = currentIndex >= 0 ? nodes[currentIndex] : null;
  const canGoBack = currentIndex > 0;
  const canGoForward = currentIndex >= 0 && currentIndex < nodes.length - 1;

  const saveAsNode = () => {
    const text = editorText.trim();
    if (!text) {
      return;
    }

    const base = nodes.slice(0, currentIndex + 1);
    const newNode: DoublyNode = { id: nextId, text };

    setNodes([...base, newNode]);
    setCurrentIndex(base.length);
    setNextId((prev) => prev + 1);
    setEditorText(text);
  };

  const insertMiddle = () => {
    const text = editorText.trim();
    if (!text) {
      return;
    }

    const insertIndex = Math.floor(nodes.length / 2);
    const newNode: DoublyNode = { id: nextId, text };
    const updated = [...nodes.slice(0, insertIndex), newNode, ...nodes.slice(insertIndex)];

    setNodes(updated);
    setCurrentIndex(insertIndex);
    setNextId((prev) => prev + 1);
    setEditorText(text);
  };

  const deleteCurrent = () => {
    if (currentIndex < 0 || nodes.length === 0) {
      return;
    }

    const updated = nodes.filter((_, index) => index !== currentIndex);
    setNodes(updated);

    if (updated.length === 0) {
      setCurrentIndex(-1);
      setEditorText("");
      return;
    }

    const targetIndex = currentIndex >= updated.length ? updated.length - 1 : currentIndex;
    setCurrentIndex(targetIndex);
    setEditorText(updated[targetIndex].text);
  };

  const deleteMiddle = () => {
    if (nodes.length === 0) {
      return;
    }

    const deleteIndex = Math.floor((nodes.length - 1) / 2);
    const updated = nodes.filter((_, index) => index !== deleteIndex);
    setNodes(updated);

    if (updated.length === 0) {
      setCurrentIndex(-1);
      setEditorText("");
      return;
    }

    const targetIndex = Math.min(currentIndex, updated.length - 1);
    setCurrentIndex(Math.max(targetIndex, 0));
    setEditorText(updated[Math.max(targetIndex, 0)].text);
  };

  const handleBack = () => {
    if (!canGoBack) {
      return;
    }
    const targetIndex = currentIndex - 1;
    setCurrentIndex(targetIndex);
    setEditorText(nodes[targetIndex].text);
  };

  const handleForward = () => {
    if (!canGoForward) {
      return;
    }
    const targetIndex = currentIndex + 1;
    setCurrentIndex(targetIndex);
    setEditorText(nodes[targetIndex].text);
  };

  return (
    <main className="min-h-screen bg-zinc-800 px-5 py-10 text-zinc-100 sm:px-10">
      <section className="mx-auto w-full max-w-5xl rounded-2xl bg-zinc-300 px-4 py-6 text-zinc-900 shadow-2xl sm:px-8 sm:py-8">
        <div className="mb-3">
          <Link
            href="/"
            className="rounded-lg border border-zinc-700 px-3 py-1 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-200"
          >
            ← 처음 화면
          </Link>
        </div>
        <h1 className="text-2xl font-semibold sm:text-4xl">Doubly linked list</h1>
        <p className="mt-1 text-base sm:text-xl">웹브라우저의 뒤로가기, 앞으로 가기 구현</p>

        <div className="mt-8 overflow-hidden rounded-[2rem] bg-zinc-500">
          <div className="grid min-h-72 grid-cols-[96px_1fr_96px] sm:min-h-80 sm:grid-cols-[170px_1fr_170px]">
            <button
              type="button"
              onClick={handleBack}
              disabled={!canGoBack}
              className="flex h-full flex-col items-center justify-center border-r-4 border-zinc-300 text-zinc-100 transition hover:bg-zinc-600 disabled:cursor-not-allowed disabled:opacity-50"
            >
              <span className="text-6xl leading-none">←</span>
              <span className="mt-2 text-3xl leading-none">prev</span>
            </button>

            <textarea
              value={editorText}
              onChange={(event) => setEditorText(event.target.value)}
              onKeyDown={(event) => {
                if (event.key === "Enter" && !event.shiftKey) {
                  event.preventDefault();
                  saveAsNode();
                }
              }}
              placeholder="내용을 작성하고 Enter를 누르면 새 노드가 생성됩니다"
              className="h-full w-full resize-none bg-zinc-500 px-6 py-6 text-2xl leading-relaxed text-zinc-100 placeholder:text-zinc-100/80 outline-none sm:text-3xl"
            />

            <button
              type="button"
              onClick={handleForward}
              disabled={!canGoForward}
              className="flex h-full flex-col items-center justify-center border-l-4 border-zinc-300 text-zinc-100 transition hover:bg-zinc-600 disabled:cursor-not-allowed disabled:opacity-50"
            >
              <span className="text-6xl leading-none">→</span>
              <span className="mt-2 text-3xl leading-none">next</span>
            </button>
          </div>
        </div>

        <div className="mt-6 flex flex-wrap items-center justify-between gap-3">
          <p className="text-4xl font-medium">{currentNode ? `노드${currentNode.id}` : "노드 없음"}</p>
          <p className="text-sm text-zinc-700">전체 노드 수: {nodes.length}</p>
        </div>

        <div className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          <button
            type="button"
            onClick={saveAsNode}
            className="rounded-lg bg-zinc-800 px-4 py-3 text-sm font-semibold text-zinc-100 transition hover:bg-zinc-700"
          >
            현재 뒤 삽입
          </button>
          <button
            type="button"
            onClick={deleteCurrent}
            disabled={currentIndex < 0}
            className="rounded-lg border border-zinc-700 px-4 py-3 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300 disabled:cursor-not-allowed disabled:opacity-50"
          >
            현재 노드 삭제
          </button>
          <button
            type="button"
            onClick={insertMiddle}
            className="rounded-lg border border-zinc-700 px-4 py-3 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300"
          >
            중간 삽입
          </button>
          <button
            type="button"
            onClick={deleteMiddle}
            disabled={nodes.length === 0}
            className="rounded-lg border border-zinc-700 px-4 py-3 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300 disabled:cursor-not-allowed disabled:opacity-50"
          >
            중간 삭제
          </button>
        </div>

        <div className="mt-5 rounded-xl border border-zinc-500 bg-zinc-200 p-3">
          <p className="mb-2 text-sm font-semibold text-zinc-800">연결 구조 시각화</p>
          <div className="flex flex-wrap items-center gap-2">
            {nodes.map((node, index) => (
              <div key={node.id} className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => {
                    setCurrentIndex(index);
                    setEditorText(node.text);
                  }}
                  className={`rounded-lg border px-3 py-2 text-sm font-semibold ${
                    index === currentIndex
                      ? "border-zinc-900 bg-zinc-900 text-zinc-100"
                      : "border-zinc-500 bg-zinc-100 text-zinc-800"
                  } transition hover:opacity-85`}
                >
                  노드{node.id}
                </button>
                {index < nodes.length - 1 ? <span className="text-zinc-600">↔</span> : null}
              </div>
            ))}
            {nodes.length === 0 ? (
              <p className="text-sm text-zinc-700">아직 노드가 없습니다. 내용을 입력하고 Enter를 눌러 시작하세요.</p>
            ) : null}
          </div>
        </div>

        <p className="mt-3 text-sm text-zinc-700">
          Enter 또는 현재 뒤 삽입을 누르면 현재 노드 뒤에 삽입됩니다. 중간 삽입/중간 삭제도 함께 시연할 수 있습니다.
        </p>

        <div className="mt-3">
          <button
            type="button"
            onClick={() => {
              setNodes([]);
              setCurrentIndex(-1);
              setNextId(1);
              setEditorText("");
            }}
            className="rounded-lg border border-zinc-700 px-4 py-2 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-200"
          >
            전체 초기화
          </button>
        </div>
      </section>
    </main>
  );
}
