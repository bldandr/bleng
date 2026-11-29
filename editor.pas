{$mode objfpc}{$H+}

unit editor;
    
interface

uses RayLib, TypesEditor;
    
implementation
    
var f: text;

{Процедура, которая читает файл в динамический список}
procedure LoadFile(dir: string; var List: pList; var Lines: pLine);
var c: char; 
    tz: pList; tzLines: pLine; 
begin
    assign(f, dir);
    reset(f);

    new(tz); 
    List := tz;
    tz^.next := nil;
    tz^.prev := nil;

    new(lines);
    tzLines := lines;
    tzLines^.next := nil;
    tzLines^.prev := nil;
    tzLines^.line := tz;

    while not eof(f) do 
    begin
        read(f, tz^.c);
        new(tz^.next);
        tz^.next^.prev := tz;
        tz := tz^.next;
        tz^.next := nil;
    end;

    tz := tz^.prev;
    dispose(tz^.next);
    tz^.next := nil;

    tz := list;

    while tz <> nil do
    begin
        if tz^.c = #10 then
        begin
            if tz^.next <> nil then
            begin
                new(tzLines^.next);

                tzLines^.next^.prev := tzLines;
                tzLines := tzLines^.next;
                tzLines^.next := nil;


                tzLines^.line := tz^.next;
            end;
        end; 

        tz := tz^.next;
    end;
end;

{Процедуар, которая выводит динамический список в консоль}
procedure WriteFile(tz: pLine);
var chars: pList;
begin
    while tz <> nil do
    begin
        if tz^.line^.c <> #10 then 
        begin
            chars := tz^.line;

            while (chars <> nil)and(chars^.c <> #10) do 
            begin
                write(chars^.c);

                chars := chars^.next;
            end;
            writeln;
        end
        else writeln;

        tz := tz^.next;
    end;
end;

{Процедура отрисовки текста в IDE}
procedure DrawTextFile(x, y: integer; tz: pList);
var text: string;
begin
    while tz <> nil do
    begin
        if tz^.c = #10 then
        begin
            y := y + 25;
            x := 10;
        end
        else
        begin
            text := tz^.c;
            DrawText(PChar(text), x, y, 20, RAYWHITE);
            x := x + 12;
        end;
        tz := tz^.next;
    end;
end;

{Процедура, которая рисует всю IDE}
procedure DrawAll;
begin
    while not WindowShouldClose do
    begin
        BeginDrawing;
            ClearBackground(PURPLE);
            DrawTextFile(10, 10, list);
        EndDrawing;
    end;
end;

begin
    LoadFile('main.b', list, lines);

    InitWindow(1000, 800, 'Bleng IDE');
    SetTargetFPS(60);

    DrawAll;
end.