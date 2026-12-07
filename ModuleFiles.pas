unit ModuleFiles;
    
interface
    
uses MyTypes, SystemFunc;

implementation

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
var variable: pValue; f: File;
begin
    f := File(pVarArray(var_)^[1].k^.data^);
    variable := pVarArray(var_)^[2].v;

    case variable^.type_ of 
        cmInt: BlockRead(f, variable^.i, sizeof(variable^.i));
        cmChar: BlockRead(f, variable^.c, sizeof(variable^.c));
    end;
end;

begin
    varsmod[1] := cmString; varsmod[2] := cmInt;
    InitFunc(Func, 'OpenFile', 2, @OpenFile, varsmod, cmFile);

    varsmod[1] := cmFile; 
    InitFunc(Func, 'CloseFile', 1, @CloseFile, varsmod, cmName);

    varsmod[1] := cmFile; varsmod[2] := cmVar;
    InitFunc(Func, 'ReadFile', 2, @ReadFile, varsmod, cmName);
    func^.vars^.next^.typeArray := cmVoid;

end.