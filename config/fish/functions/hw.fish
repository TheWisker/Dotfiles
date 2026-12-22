function hw --wraps='inxi -b' --description 'alias hw=inxi -b'
    inxi -b $argv
end
