unit ModuleFiles;
    
interface
    
uses MyTypes, SystemFunc;

implementation

type pFile = ^file;

var varsmod: tIdentArray;

function OpenFile(var_: pointer):tValue;
var dir: string; rez: longint; 
    f: File;
    res: tValue; 
begin
    dir := pString(pVarArray(var_)^[1].s)^;
    rez := pVarArray(var_)^[2].i;

    assign(f, dir);

    case rez of 
        0: reset(f, 1);
        1: rewrite(f, 1);
    end;

    res.type_ := cmCustom;
    new(res.k); res.k^.type_ := cmFile;

    GetMem(res.k^.data, sizeof(f));
    File(res.k^.data^) := f;

    OpenFile := res;
end;

function CloseFile(var_: pointer):tValue;
var f: File;
begin
    f := File(pVarArray(var_)^[1].k^.data^);

    close(f);
end;

function ReadFile(var_: pointer):tValue;
var variable: pValue; f: ^File; c: char;
begin
    f := @File(pVarArray(var_)^[1].k^.data^);
    variable := pVarArray(var_)^[2].v;

    case variable^.type_ of 
        cmInt: 
        begin
            variable^.i := 0;

            BlockRead(f^, c, sizeof(c));
            while (c in [' ', #10, #13]) and not eof(f^) do BlockRead(f^, c, sizeof(c));

            while not (c in [' ', #10, #13]) and not eof(f^) do
            begin
                if c in ['0'..'9'] then
                begin
                    variable^.i := variable^.i * 10;
                    variable^.i := variable^.i + ord(c) - ord('0');
                end
                else Error('Некорректные символы для чтения в числовую переменную в файле.', cmName, cmName);

                BlockRead(f^, c, sizeof(c));
            end;
        end;
        cmChar: BlockRead(f^, variable^.c, sizeof(variable^.c));
        cmString:
        begin
            if variable^.s = nil then new(variable^.s);

            variable^.s^ := '';

            BlockRead(f^, c, sizeof(c));

            while not (c in [#10, #13]) and not eof(f^) do
            begin
                variable^.s^ := variable^.s^ + c;
                BlockRead(f^, c, sizeof(c));
            end;
        end;
    end;
end;

procedure WriteIntInFile(n: longint; f: pFile);
var c: char;
begin
    c := chr(n mod 10 + ord('0'));
    if (n div 10) <> 0 then
    begin
        WriteIntInFile(n div 10, f);

        BlockWrite(f^, c, sizeof(c));
    end
    else BlockWrite(f^, c, sizeof(c));
end;

function WriteFile(var_: pointer):tValue;
var variable: tValue; f: ^File; c: char; i: integer;
begin
    f := @File(pVarArray(var_)^[1].k^.data^);
    variable := pVarArray(var_)^[2];

    case variable.type_ of
        cmChar: BlockWrite(f^, variable.c, sizeof(variable.c));
        cmString: 
        begin
            for i := 1 to length(variable.s^) do
                BlockWrite(f^, variable.s^[i], sizeof(variable.s^[i]));
        end;
        cmInt: WriteIntInFile(variable.i, f);
    end;
end;

function NotEndFile(var_: pointer):tValue;
var f: ^File; res: tValue;
begin
    f := @File(pVarArray(var_)^[1].k^.data^);

    res.type_ := cmBool;
    res.b := not eof(f^);

    NotEndFile := res;
end;

function FileSeek(var_: pointer):tValue;
var f: pFile; res: tValue;
begin
    f := @File(pVarArray(var_)^[1].k^.data^);

    res.type_ := cmInt;
    seek(f^, res.i);

    FileSeek := res;
end;

begin
    varsmod[1] := cmString; varsmod[2] := cmInt;
    InitFunc(Func, 'OpenFile', 2, @OpenFile, varsmod, cmFile);

    varsmod[1] := cmFile; 
    InitFunc(Func, 'CloseFile', 1, @CloseFile, varsmod, cmName);

    varsmod[1] := cmFile; varsmod[2] := cmVar;
    InitFunc(Func, 'ReadFile', 2, @ReadFile, varsmod, cmName);
    func^.vars^.next^.typeArray := cmVoid;

    varsmod[1] := cmFile; varsmod[2] := cmVoid;
    InitFunc(Func, 'WriteFile', 2, @WriteFile, varsmod, cmName);

    varsmod[1] := cmFile;
    InitFunc(Func, 'NotEndFile', 1, @NotEndFile, varsmod, cmBool);

    varsmod[1] := cmFile; varsmod[2] := cmInt;
    InitFunc(Func, 'FileSeek', 2, @FileSeek, varsmod, cmName);
end.