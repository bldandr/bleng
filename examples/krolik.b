struct tKoords {
    int x, y;
};

int gameOver, bombActive, weight, height, kdx, kdy, kills;

tKoords krolic, hunter, bomb;

func DrawKrolic {
    DrawCircle(krolic.x, krolic.y, 30, 8);               
    DrawEllipse(krolic.x - 15, krolic.y - 30, 6, 15, 8); 
    DrawEllipse(krolic.x + 15, krolic.y - 30, 6, 15, 8);    
    DrawEllipse(krolic.x + 13, krolic.y - 13, 5, 8, 15);
    DrawEllipse(krolic.x - 13, krolic.y - 13, 5, 8, 15);
    DrawCircle(krolic.x - 13, krolic.y - 13, 3, 0);
    DrawCircle(krolic.x + 13, krolic.y - 13, 3, 0);
    DrawCircle(krolic.x, krolic.y, 4, 12); 
};

func DrawOhotnik { 
    DrawCircle(hunter.x, hunter.y, 15, 12);
    DrawCircle(hunter.x, hunter.y, 13, 11);
    DrawLine(hunter.x - 20, hunter.y, hunter.x + 20, hunter.y, 12);
    DrawLine(hunter.x, hunter.y - 20, hunter.x, hunter.y + 20, 12);
};

func DrawBomb {
    DrawCircle(bomb.x, bomb.y, 15, 0);
    DrawCircle(bomb.x - 3, bomb.y - 3, 4, 7);
};

func ObrBomb(var int bombTimer) {
    int rasst;

    if bombActive == 0 then {
        bombTimer = bombTimer - 1;
        if bombTimer == 0 then {
            bomb.x = krolic.x;
            bomb.y = krolic.y;
            bombActive = 1;
            bombTimer = 60;
        };
    } 
    else {
        bombTimer = bombTimer - 1;
        if bombTimer == 0 then {
            bombActive = 0;
            bombTimer = 120;
                    
            rasst = (bomb.x - hunter.x) * (bomb.x - hunter.x) + (bomb.y - hunter.y) * (bomb.y - hunter.y);
            if rasst < 22500 then {
                gameOver = 1;
            };
        };
    };
};

func ObrPlayer {
    int rasst;
    if IsKeyDown(87) then {hunter.y = hunter.y - 5}; # W
    if IsKeyDown(83) then {hunter.y = hunter.y + 5}; # S
    if IsKeyDown(65) then {hunter.x = hunter.x - 5}; # A
    if IsKeyDown(68) then {hunter.x = hunter.x + 5}; # D

    if IsKeyPressed(32) then { # пробел
        rasst = (krolic.x - hunter.x) * (krolic.x - hunter.x) + (krolic.y - hunter.y) * (krolic.y - hunter.y);
                
        if rasst <= 1600 then {
            krolic.x = random(50, weight);
            krolic.y = random(50, height);
            kills = kills + 1;
        };
    };
};

func ObrKrolic {
    if random(0, 20) == 0 then {
        kdx = random(0-4, 4);
        kdy = random(0-4, 4);
    };

    krolic.x = krolic.x + kdx;
    krolic.y = krolic.y + kdy;

    if krolic.x < 50 then {kdx = 4};
    if krolic.x > weight-50 then {kdx = 0-4};
    if krolic.y < 50 then {kdy = 4};
    if krolic.y > height-50 then {kdy = 0-4};
}

func main {
    int bombTimer;

    krolic.x = 250; krolic.y = 250;
    
    hunter.x = 200; hunter.y = 200;
    
    bomb.x = 0; bomb.y = 0;
    kdx = 0;  kdy = 0;
    bombActive = 0;
    bombTimer = 120;
    
    gameOver = 0;
    weight = 960; height = 480;
    kills = 0;

    InitGraph(weight, height, "Охота на кролика");

    while WindowNotClose do {
        
        if gameOver == 0 then {
            ObrPlayer; 
            ObrKrolic;
            ObrBomb(bombTimer);
        };
        # Рисованеи
        BeginDrawing;
            if gameOver == 0 then {
                ClearBackground(11);
                
                if bombActive == 1 then {DrawBomb};
              
                DrawKrolic;
                DrawOhotnik;

                DrawText("Kills: ", 10, 10, 25, 15);
                DrawText(str(kills), 80, 10, 25, 15);
            } 
            else {DrawCircle(random(0, weight), random(0, height), 15, random(0, 15))};

        EndDrawing;
    }
}