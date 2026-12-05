function tf = isAbsolutePath(p)
% isAbsolutePath - True if P is an absolute path (purely syntactic).
%
% Windows: drive-absolute ("C:\" or "C:/") or UNC ("\\server", "//server").
% Elsewhere: starts with "/". Does not touch the filesystem.
%
% Syntax:
%  tf = mlock.internal.isAbsolutePath(p) Classify path P.
%
% Input Arguments:
%  - p (string) - A path.
%
% Output Arguments:
%  - tf (logical) - True when P is absolute.
p = char(p);
if ispc
    tf = ~isempty(regexp(p, '^([A-Za-z]:[\\/]|\\\\|//)', 'once'));
else
    tf = startsWith(p, '/');
end
end
