"use client";

import Link from "next/link";
import { useState } from "react";

type SinglyNode = {
  id: number;
  name: string;
  age: string;
  studentId: string;
};

export default function SinglyPage() {
  const [nodes, setNodes] = useState<SinglyNode[]>([
    { id: 1, name: "학생 1", age: "20", studentId: "26" },
  ]);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [nextId, setNextId] = useState(2);

  const [studentName, setStudentName] = useState("");
  const [studentAge, setStudentAge] = useState("");
  const [studentNumber, setStudentNumber] = useState("");

  const currentNode = currentIndex >= 0 ? nodes[currentIndex] : null;
  const canGoNext = currentIndex >= 0 && currentIndex < nodes.length - 1;

  const makeNodeFromForm = (): SinglyNode | null => {
    const inputName = studentName.trim();
    const age = studentAge.trim();
    const studentId = studentNumber.trim();
    if (!age || !studentId) {
      return null;
    }
    const name = inputName || `학생 ${nextId}`;
    return { id: nextId, name, age, studentId };
  };

  const clearForm = () => {
    setStudentName("");
    setStudentAge("");
    setStudentNumber("");
  };

  const appendNode = () => {
    const newNode = makeNodeFromForm();
    if (!newNode) {
      return;
    }

    setNodes((prev) => [...prev, newNode]);
    setCurrentIndex(nodes.length);
    setNextId((prev) => prev + 1);
    clearForm();
  };

  const insertMiddle = () => {
    const newNode = makeNodeFromForm();
    if (!newNode) {
      return;
    }

    const insertIndex = Math.floor(nodes.length / 2);
    const updated = [...nodes.slice(0, insertIndex), newNode, ...nodes.slice(insertIndex)];

    setNodes(updated);
    setCurrentIndex(insertIndex);
    setNextId((prev) => prev + 1);
    clearForm();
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
      return;
    }

    if (currentIndex > deleteIndex) {
      setCurrentIndex(currentIndex - 1);
      return;
    }

    if (currentIndex === deleteIndex) {
      setCurrentIndex(Math.max(0, deleteIndex - 1));
    }
  };

  return (
    <main className="min-h-screen bg-zinc-800 px-5 py-10 text-zinc-100 sm:px-10">
      <section className="mx-auto w-full max-w-6xl rounded-sm bg-zinc-200 px-6 py-8 text-zinc-900 shadow-2xl sm:px-12 sm:py-10">
        <div className="mb-3">
          <Link
            href="/"
            className="rounded-lg border border-zinc-700 px-3 py-1 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300"
          >
            ← 처음 화면
          </Link>
        </div>

        <h1 className="text-2xl font-semibold sm:text-5xl">singly linked list</h1>
        <p className="mt-1 text-lg sm:text-4xl">학생 정보 저장</p>

        <div className="mt-8 rounded-[2.2rem] bg-zinc-500">
          <div className="grid min-h-64 grid-cols-[1fr_86px] overflow-hidden rounded-[2.2rem] sm:min-h-72 sm:grid-cols-[1fr_140px]">
            <div className="px-8 py-8 text-zinc-100 sm:px-12 sm:py-10">
              {currentNode ? (
                <div className="space-y-1 text-3xl leading-tight sm:text-5xl">
                  <p>{currentNode.name}</p>
                  <p>나이: {currentNode.age}</p>
                  <p>학번: {currentNode.studentId}</p>
                </div>
              ) : (
                <p className="text-2xl sm:text-4xl">노드가 없습니다.</p>
              )}
            </div>
            <div className="border-l-4 border-zinc-200" />
          </div>
        </div>

        <p className="mt-3 text-center text-4xl font-medium sm:text-5xl">
          {currentNode ? `노드${currentNode.id}` : "노드 없음"}
        </p>

        <div className="mt-8 grid gap-3 sm:grid-cols-3">
          <input
            value={studentName}
            onChange={(event) => setStudentName(event.target.value)}
            placeholder="학생 이름 (선택)"
            className="rounded-lg border border-zinc-500 bg-zinc-100 px-4 py-3 text-zinc-900 outline-none focus:border-zinc-800"
          />
          <input
            value={studentAge}
            onChange={(event) => setStudentAge(event.target.value)}
            placeholder="나이"
            className="rounded-lg border border-zinc-500 bg-zinc-100 px-4 py-3 text-zinc-900 outline-none focus:border-zinc-800"
          />
          <input
            value={studentNumber}
            onChange={(event) => setStudentNumber(event.target.value)}
            placeholder="학번"
            className="rounded-lg border border-zinc-500 bg-zinc-100 px-4 py-3 text-zinc-900 outline-none focus:border-zinc-800"
          />
        </div>

        <div className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
          <button
            type="button"
            onClick={appendNode}
            className="rounded-lg bg-zinc-800 px-4 py-3 text-sm font-semibold text-zinc-100 transition hover:bg-zinc-700"
          >
            끝에 노드 추가
          </button>
          <button
            type="button"
            onClick={insertMiddle}
            className="rounded-lg bg-zinc-800 px-4 py-3 text-sm font-semibold text-zinc-100 transition hover:bg-zinc-700"
          >
            중간 삽입
          </button>
          <button
            type="button"
            onClick={deleteMiddle}
            className="rounded-lg border border-zinc-700 px-4 py-3 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300"
          >
            중간 삭제
          </button>
          <button
            type="button"
            onClick={() => setCurrentIndex(0)}
            className="rounded-lg border border-zinc-700 px-4 py-3 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300"
          >
            head로 이동
          </button>
          <button
            type="button"
            onClick={() => setCurrentIndex((prev) => prev + 1)}
            disabled={!canGoNext}
            className="rounded-lg border border-zinc-700 px-4 py-3 text-sm font-semibold text-zinc-800 transition hover:bg-zinc-300 disabled:cursor-not-allowed disabled:opacity-50"
          >
            next로 이동
          </button>
        </div>

        <div className="mt-5 rounded-xl border border-zinc-500 bg-zinc-100 p-3">
          <p className="mb-2 text-sm font-semibold text-zinc-800">단일 연결 구조</p>
          <div className="flex flex-wrap items-center gap-2">
            {nodes.map((node, index) => (
              <div key={node.id} className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => setCurrentIndex(index)}
                  className={`rounded-lg border px-3 py-2 text-sm font-semibold ${
                    index === currentIndex
                      ? "border-zinc-900 bg-zinc-900 text-zinc-100"
                      : "border-zinc-500 bg-zinc-200 text-zinc-800"
                  } transition hover:opacity-85`}
                >
                  노드{node.id}
                </button>
                {index < nodes.length - 1 ? <span className="text-zinc-700">→</span> : null}
              </div>
            ))}
          </div>
        </div>
      </section>
    </main>
  );
}
