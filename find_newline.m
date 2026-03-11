function idx_out = find_newline(str, idx_in)
% FIND_NEWLINE: Locate the position of the newline character in a string.
%
% This helper function is used to find the position of the newline character
% in a string starting from a given index. It is useful for parsing text data
% in the Bruker data files.
%
% Parameters:
%   str - The input string to search.
%   idx_in - The starting index to search from.
%
% Returns:
%   idx_out - The index of the newline character after the given starting index.
idx_out = 1;
while str(idx_in+idx_out)~=char(10)
    idx_out = idx_out+1;
end
end
