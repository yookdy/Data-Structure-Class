const board = document.getElementById("board");
const moveLog = document.getElementById("moveLog");
const statusEl = document.getElementById("status");
const startBtn = document.getElementById("startBtn");
const diskInput = document.getElementById("diskCount");
const pegElements = Array.from(document.querySelectorAll(".peg"));

const PEG_X = {
  1: 16.666,
  2: 50,
  3: 83.333,
};

const BASE_Y = 22;
const DISK_H = 24;

let game = {
  n: 0,
  pegs: { 1: [], 2: [], 3: [] },
  selectedPeg: null,
  moveCount: 0,
  optimalCount: null,
  finished: false,
};

function colorBySize(size, max) {
  const hue = 16 + ((size - 1) / Math.max(1, max - 1)) * 210;
  return `hsl(${hue}, 85%, 56%)`;
}

function createState(n) {
  board.querySelectorAll(".disk").forEach((el) => el.remove());
  moveLog.innerHTML = "";

  const pegs = {
    1: [],
    2: [],
    3: [],
  };

  for (let size = n; size >= 1; size -= 1) {
    pegs[1].push(size);

    const disk = document.createElement("div");
    disk.className = "disk";
    disk.dataset.size = String(size);
    disk.style.width = `${56 + size * 16}px`;
    disk.style.background = colorBySize(size, n);
    disk.style.left = `${PEG_X[1]}%`;
    disk.style.bottom = `${BASE_Y + (n - size) * DISK_H}px`;
    board.appendChild(disk);
  }

  return pegs;
}

function updateDiskPosition(size, peg, level) {
  const disk = board.querySelector(`.disk[data-size='${size}']`);
  disk.style.left = `${PEG_X[peg]}%`;
  disk.style.bottom = `${BASE_Y + level * DISK_H}px`;
}

function clearPegSelection() {
  game.selectedPeg = null;
  pegElements.forEach((peg) => peg.classList.remove("selected"));
}

function showProgressStatus() {
  const minText = game.optimalCount === null ? "계산 중" : `${game.optimalCount}`;
  statusEl.textContent = `이동 횟수: ${game.moveCount}회 (최소 ${minText}회)`;
}

function appendMoveLog(from, to) {
  const item = document.createElement("li");
  item.textContent = `${game.moveCount}. ${from}번 -> ${to}번`;
  moveLog.appendChild(item);
  moveLog.scrollTop = moveLog.scrollHeight;
}

function attemptMove(fromPeg, toPeg) {
  if (fromPeg === toPeg) {
    clearPegSelection();
    return;
  }

  const fromStack = game.pegs[fromPeg];
  const toStack = game.pegs[toPeg];
  const disk = fromStack[fromStack.length - 1];

  if (disk === undefined) {
    statusEl.textContent = "선택한 출발 기둥에 원판이 없습니다.";
    clearPegSelection();
    return;
  }

  const topTarget = toStack[toStack.length - 1];
  if (topTarget !== undefined && disk > topTarget) {
    statusEl.textContent = "큰 원판을 작은 원판 위에 놓을 수 없습니다.";
    clearPegSelection();
    return;
  }

  fromStack.pop();
  const level = toStack.length;
  toStack.push(disk);
  game.moveCount += 1;

  updateDiskPosition(disk, toPeg, level);
  appendMoveLog(fromPeg, toPeg);
  clearPegSelection();

  if (game.pegs[3].length === game.n) {
    game.finished = true;
    const optimalDone = game.optimalCount !== null && game.moveCount === game.optimalCount;
    statusEl.textContent = optimalDone
      ? `클리어! 최소 횟수(${game.optimalCount}회)로 성공했습니다.`
      : `클리어! 총 ${game.moveCount}회 이동했습니다. (최소 ${game.optimalCount}회)`;
    return;
  }

  showProgressStatus();
}

function handlePegClick(pegNum) {
  if (game.finished) {
    return;
  }

  if (game.selectedPeg === null) {
    if (game.pegs[pegNum].length === 0) {
      statusEl.textContent = "원판이 있는 기둥을 먼저 선택하세요.";
      return;
    }
    game.selectedPeg = pegNum;
    pegElements.forEach((peg) => {
      const value = Number(peg.dataset.peg);
      peg.classList.toggle("selected", value === pegNum);
    });
    statusEl.textContent = `${pegNum}번 기둥 선택됨. 도착 기둥을 선택하세요.`;
    return;
  }

  attemptMove(game.selectedPeg, pegNum);
}

async function startGame() {
  const n = Number(diskInput.value);
  if (!Number.isInteger(n) || n < 1 || n > 10) {
    alert("원판 개수는 1~10 사이 정수로 입력해주세요.");
    return;
  }

  game = {
    n,
    pegs: createState(n),
    selectedPeg: null,
    moveCount: 0,
    optimalCount: null,
    finished: false,
  };
  clearPegSelection();
  statusEl.textContent = "새 게임 시작! 출발 기둥과 도착 기둥을 차례로 클릭하세요.";

  try {
    const res = await fetch(`/api/hanoi?n=${n}`);
    const data = await res.json();
    if (res.ok && typeof data.count === "number") {
      game.optimalCount = data.count;
      showProgressStatus();
      return;
    }
    throw new Error(data.error || "서버 오류");
  } catch (err) {
    statusEl.textContent = `게임은 진행 가능하지만 최소 횟수 계산에 실패했습니다: ${err.message}`;
  }
}

pegElements.forEach((peg) => {
  peg.addEventListener("click", () => handlePegClick(Number(peg.dataset.peg)));
});

startBtn.addEventListener("click", startGame);
window.addEventListener("load", startGame);
