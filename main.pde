// ==========================================
// Suika Game
// ==========================================

// --- 設定値 ---
final int WINDOW_W = 250;
final int WINDOW_H = 510;
final float GRAVITY = 0.5;      // 重力
final float BOUNCE = 0.2;       // 反発係数
final float FRICTION = 0.98;    // 摩擦
final float DEAD_LINE_Y = 0.3*WINDOW_H;    // ゲームオーバー判定ライン

// 果物の定義
color[] FRUIT_COLORS = {
    #FF0000, #FF5555, #AA00CC, #FFAA00, #FF7700, 
    #FF0000, #FFFF55, #FFCCCC, #FFFF00, #77FF77, 
    #00AA00
};
float[] FRUIT_SIZES = {
    20, 25, 40, 50, 60, 70, 80, 90, 110, 120, 150
};

// --- 変数 ---
ArrayList<Fruit> fruits;
Fruit nextFruit; 
int nextFruitType = 0; // 次に出現する果物の種類を保持
int score = 0;
int bestScore = 0;     // ベストスコア用変数

// ゲームの状態管理 (0:タイトル, 1:プレイ中, 2:ゲームオーバー)
int gameState = 0;

// ボタンの座標定義（クリック判定用）
float btnRetryX, btnRetryY, btnTitleX, btnTitleY;
float btnW = 100;
float btnH = 40;

void settings() {
    size(WINDOW_W, WINDOW_H);
}

void setup() {
    frameRate(60);
    fruits = new ArrayList<Fruit>();
    textSize(32);
    
    // 最初の1個目と、その次の「NEXT」を決める
    nextFruitType = int(random(0, 4));
    spawnNextFruit();

    // ボタンの位置計算（画面中央に配置）
    btnRetryX = width/2 - 50; 
    btnRetryY = height/2 + 60;
    btnTitleX = width/2 - 50;
    btnTitleY = height/2 + 110;
}

void draw() {
    background(250, 240, 220); // 背景色

    // ベストスコア更新
    if (score > bestScore) {
        bestScore = score;
    }

    // 状態によって描画を切り替え
    if (gameState == 0) {
        drawTitleScreen();
    } else if (gameState == 1) {
        drawGameScreen();
    } else if (gameState == 2) {
        // ゲーム画面を裏に描画したままオーバー画面を重ねる
        drawGameScreen();
        drawGameOverScreen();
    }
}

// --- 各画面の描画関数 ---

// タイトル画面
void drawTitleScreen() {
    textAlign(CENTER, CENTER);
    fill(20, 20, 20);
    textSize(32);
    text("SUIKA GAME", width/2, height/3);
    
    textSize(16);
    fill(100);
    text("Click to Start", width/2, height/2 + 20);
    
    // 装飾用の果物を少し表示
    fill(FRUIT_COLORS[3]);
    ellipse(width/2, height/2 - 40, 40, 40);
}

// プレイ中の画面
void drawGameScreen() {
    // 1. デッドラインの描画
    stroke(255, 0, 0, 150);
    strokeWeight(2);
    line(0, DEAD_LINE_Y, width, DEAD_LINE_Y);
    
    // 2. プレイヤー操作（次の果物）
    if (nextFruit != null && gameState == 1) {
        nextFruit.x = constrain(mouseX, nextFruit.r, width - nextFruit.r);
        nextFruit.y = 0.3*WINDOW_H - 40; 
        nextFruit.display();
        
        // ガイドライン
        stroke(200);
        strokeWeight(1);
        line(nextFruit.x, nextFruit.y, nextFruit.x, height);
    }

    // 3. フルーツ進化
    if (gameState == 1) {
        for (Fruit f : fruits) {
            f.update();
        }
        handleCollisions();
    }

    // 4. 描画
    for (Fruit f : fruits) {
        f.display();
    }
    
    // スコア表示
    drawScoreWindow();
    
    // ベストスコア表示
    drawBestScoreWindow();

    // NEXT果物の表示
    drawNextWindow();
}

// スコアを表示するウィンドウ
void drawScoreWindow() {
    float boxX = WINDOW_W/2 - 0.3*WINDOW_W;
    float boxY = WINDOW_H/15;

    // 背景枠
    fill(255, 200);
    stroke(200);
    strokeWeight(2);
    rectMode(CENTER);
    rect(boxX, boxY, 40, 50, 5);
    rectMode(CORNER); // モードを戻す
    
    // SCORE
    fill(80);
    textSize(12);
    textAlign(CENTER, TOP);
    text("SCORE", boxX, boxY - 20);
    textSize(16);
    text(score, boxX, boxY);
}

// ベストスコアを表示するウィンドウ
void drawBestScoreWindow() {
    float boxX = width - WINDOW_W/2;
    float boxY = WINDOW_H/15;

    // 背景枠
    fill(255, 200);
    stroke(200);
    strokeWeight(2);
    rectMode(CENTER);
    rect(boxX, boxY, 40, 50, 5);
    rectMode(CORNER); // モードを戻す
    
    // 文字
    fill(80);
    textSize(11);
    textAlign(CENTER, TOP);
    text("BEST", boxX, boxY - 22);
    text("SCORE", boxX, boxY - 12);
    textSize (16);
    text(bestScore, boxX, boxY);
}


// 次の果物を表示するウィンドウ
void drawNextWindow() {
    float boxX = WINDOW_W/2 + 0.3*WINDOW_W;
    float boxY = WINDOW_H/15;
    
    // 背景枠
    fill(255, 200);
    stroke(200);
    strokeWeight(2);
    rectMode(CENTER);
    rect(boxX, boxY, 40, 50, 5);
    rectMode(CORNER); // モードを戻す
    
    // 文字
    fill(80);
    textSize(12);
    textAlign(CENTER, TOP);
    text("NEXT", boxX, boxY - 20);
    
    // 果物
    float r = FRUIT_SIZES[nextFruitType] / 2.0;
    fill(FRUIT_COLORS[nextFruitType]);
    stroke(0);
    strokeWeight(2);
    ellipse(boxX, boxY + 5, r, r);
    
    // ハイライト
    noStroke();
    fill(255, 150);
    ellipse(boxX - r*0.15, boxY + 2.5 - r*0.05, r*0.25, r*0.2);
}

// ゲームオーバー画面
void drawGameOverScreen() {
    fill(255, 255, 255, 170);
    noStroke();
    rect(0, 0, width, height);
    
    textAlign(CENTER, CENTER);
    fill(200, 50, 50);
    textSize(40);
    text("GAME OVER", width/2, height/4);
    
    fill(50);
    textSize(24);
    text("Final Score", width/2, height/3);
    textSize(40);
    text(score, width/2, height/3 + 50);
    
    // ベストスコア表示も追加
    textSize(16);
    fill(100);
    text("Best Score: " + bestScore, width/2, height/2 + 30);
    
    // --- ボタン描画 ---
    rectMode(CORNER);
    // RETRYボタン
    fill(100, 200, 100); // 緑
    rect(btnRetryX, btnRetryY, btnW, btnH, 10);
    fill(255);
    textSize(18);
    text("RETRY", btnRetryX + btnW/2, btnRetryY + btnH/2);

    // TITLEボタン
    fill(100, 150, 200); // 青
    rect(btnTitleX, btnTitleY, btnW, btnH, 10);
    fill(255);
    textSize(18);
    text("TITLE", btnTitleX + btnW/2, btnTitleY + btnH/2);
}

// --- 入力処理 ---

void mousePressed() {
    if (gameState == 0) {
        // タイトル -> ゲーム開始
        resetGame();
        gameState = 1;
    } else if (gameState == 1) {
        // ゲーム中 -> 果物を落とす
        if (nextFruit != null) {
            fruits.add(nextFruit);
            nextFruit = null;
            spawnNextFruit();
        }
    } else if (gameState == 2) {
        // ゲームオーバー画面でのクリック判定
        
        // RETRYボタン判定
        if (mouseX >= btnRetryX && mouseX <= btnRetryX + btnW &&
            mouseY >= btnRetryY && mouseY <= btnRetryY + btnH) {
            resetGame();
            gameState = 1; // リスタート
        }
        
        // TITLEボタン判定
        if (mouseX >= btnTitleX && mouseX <= btnTitleX + btnW &&
            mouseY >= btnTitleY && mouseY <= btnTitleY + btnH) {
            gameState = 0; // タイトルへ戻る
        }
    }
}

// 次の果物を生成
void spawnNextFruit() {
    int type = nextFruitType;
    nextFruit = new Fruit(width/2, 50, type);
    nextFruit.vx = 0;
    nextFruit.vy = 0;
    // 次の果物を抽選
    nextFruitType = int(random(0, 4));
}

void resetGame() {
    fruits.clear();
    score = 0;
    // リセット時も次の果物を再抽選
    nextFruitType = int(random(0, 4));
    spawnNextFruit();
}

// 衝突，進化判定

void handleCollisions() {
    int subSteps = 8;
    for (int s = 0; s < subSteps; s++) {
        for (int i = 0; i < fruits.size(); i++) {
            Fruit f1 = fruits.get(i);
            f1.checkWalls();
            
            for (int j = i + 1; j < fruits.size(); j++) {
                Fruit f2 = fruits.get(j);
                float dx = f2.x - f1.x;
                float dy = f2.y - f1.y;
                float distSq = dx*dx + dy*dy;
                float minDist = f1.r + f2.r;
                
                if (distSq < minDist * minDist) {
                    float dist = sqrt(distSq);
                    // 進化判定
                    if (f1.type == f2.type && !f1.merged && !f2.merged && s == 0) {
                        // 最大サイズ（スイカ）かどうかチェック
                        if (f1.type < FRUIT_SIZES.length - 1) {
                            // 通常進化
                            f1.merged = true;
                            f2.merged = true;
                            
                            float newX = (f1.x + f2.x) / 2;
                            float newY = (f1.y + f2.y) / 2;
                            Fruit newFruit = new Fruit(newX, newY, f1.type + 1);
                            newFruit.vy = -2; 
                            fruits.add(newFruit);
                            score += (f1.type + 1) * 10;
                        } else {
                            // 最大サイズ（スイカ）同士なら消滅
                            f1.merged = true;
                            f2.merged = true;
                            // スコア加算
                            score += (f1.type + 1) * 10; 
                            // 新しい果物は生成しない
                        }
                    }
                    
                    // 衝突応答
                    if (dist > 0.1) {
                        float overlap = minDist - dist;
                        float force = overlap * 0.5;
                        float nx = dx / dist;
                        float ny = dy / dist;
                        f1.x -= nx * force;
                        f1.y -= ny * force;
                        f2.x += nx * force;
                        f2.y += ny * force;
                        // 垂直積み防止
                        if (abs(dx) < 2.0) {
                            float jitter = random(-0.5, 0.5);
                            f1.vx -= jitter;
                            f2.vx += jitter;
                        }

                        float dvx = f2.vx - f1.vx;
                        float dvy = f2.vy - f1.vy;
                        float vn = dvx * nx + dvy * ny;
                        if (vn < 0) {
                            float impulse = vn * (1.0 + BOUNCE) * 0.5;
                            f1.vx += impulse * nx;
                            f1.vy += impulse * ny;
                            f2.vx -= impulse * nx;
                            f2.vy -= impulse * ny;
                        }
                    }
                }
            }
        }
    }
    
    for (int i = fruits.size() - 1; i >= 0; i--) {
        if (fruits.get(i).merged) {
            fruits.remove(i);
        }
    }
}

// Fruit クラス

class Fruit {
    float x, y;
    float vx, vy;
    float r;
    int type;
    color c;
    boolean merged = false;
    
    int stayTimer = 0;
    // ラインを超えて留まっている時間を計測

    Fruit(float x, float y, int type) {
        this.x = x;
        this.y = y;
        this.type = type;
        this.r = FRUIT_SIZES[type] / 2.0;
        this.c = FRUIT_COLORS[type];
        this.vx = 0;
        this.vy = 0;
    }

    void update() {
        vy += GRAVITY;
        x += vx;
        y += vy;
        vx *= FRICTION;
        vy *= FRICTION;
        
        // ゲームオーバー判定
        if ((y - r) < DEAD_LINE_Y && abs(vy) < 2.0 && abs(vx) < 2.0 && !merged) {
            stayTimer++;
            // 60fps * 0.5秒 = 30フレーム
            if (stayTimer > 10) {
                gameState = 2;
                // ゲームオーバー状態へ移行
            }
        } else {
            stayTimer = 0;
        }
    }

    void checkWalls() {
        if (y > height - r) {
            y = height - r;
            vy *= -BOUNCE;
            vx *= 0.9;
        }
        if (x < r) {
            x = r;
            vx *= -BOUNCE;
        } else if (x > width - r) {
            x = width - r;
            vx *= -BOUNCE;
        }
    }

    void display() {
        fill(c);
        stroke(0);
        strokeWeight(2);
        ellipse(x, y, r * 2, r * 2);
        
        noStroke();
        fill(255, 150);
        ellipse(x - r*0.3, y - r*0.3, r*0.5, r*0.4);
    }
}