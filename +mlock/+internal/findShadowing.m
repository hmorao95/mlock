function hits = findShadowing(folders)
% findShadowing - Project files that would shadow core MATLAB functions.
%
% resolve puts the project on the MATLAB path before running dependency
% analysis. A project file named like a core MATLAB function (exist.m,
% which.m, fileparts.m, ...) would then run INSIDE that analysis, so merely
% locking or auditing a project would execute its code. This scans the folders
% that resolve is about to add, BEFORE they are on the path, and reports every
% such file. Class folders named after a MATLAB class (e.g. @char), which add
% methods to built-in types, are reported too.
%
% Only functions shipped in toolbox/matlab (and built-ins) count as "core":
% the dependency analysis lives there, while bundling a copy of a toolbox
% function (e.g. nanmean.m) is common and harmless.
%
% Contents.m is skipped. Every toolbox folder may hold one; help and ver read
% it as text and nothing calls it, so it cannot run during the analysis even
% though toolbox/matlab has files of the same name.
%
% Syntax:
%  hits = mlock.internal.findShadowing(folders) Scan FOLDERS.
%
% Input Arguments:
%  - folders (string) - Folders to scan (non-recursive each; pass genpath parts).
%
% Output Arguments:
%  - hits (string) - Absolute paths of the shadowing files/folders (posix '/').

hits = strings(1, 0);
codeExt = [".m" ".p" ".mlx" ".mlapp" ("." + string(mexext))];
checked = containers.Map('KeyType', 'char', 'ValueType', 'logical');
folders = unique(string(folders));
for i = 1:numel(folders)
    listing = dir(char(folders(i)));
    for k = 1:numel(listing)
        item = listing(k);
        if item.isdir
            % Class folder adding methods to a MATLAB type, e.g. @char/strtrim.m.
            if startsWith(item.name, "@") && strlength(item.name) > 1
                name = extractAfter(string(item.name), 1);
            else
                continue;
            end
        else
            [~, base, ext] = fileparts(item.name);
            if ~any(strcmpi(ext, codeExt))
                continue;
            end
            if strcmpi(ext, ".m") && strcmpi(base, "Contents")
                continue;   % toolbox description file, never called
            end
            name = string(base);
        end
        key = char(name);
        if ~isKey(checked, key)
            checked(key) = isCoreName(key);
        end
        if checked(key)
            hits(end+1) = mlock.internal.toPosix(fullfile(item.folder, item.name)); %#ok<AGROW>
        end
    end
end
hits = unique(hits);
end

% ------------------------------------------------------------------------
function tf = isCoreName(name)
% True if NAME currently resolves to a built-in or a toolbox/matlab function.
tf = false;
if ~isvarname(name)
    return;                 % not callable as a function name anyway
end
core = lower(mlock.internal.toPosix(fullfile(matlabroot, 'toolbox', 'matlab'))) + "/";
w = string(which(name, '-all'));
for j = 1:numel(w)
    s = lower(mlock.internal.toPosix(w(j)));
    if startsWith(s, "built-in") || contains(s, "is a built-in") || startsWith(s, core) ...
            || contains(s, "built-in (" + core)
        tf = true;
        return;
    end
end
end
