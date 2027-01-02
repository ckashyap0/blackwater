# sheet.sh name mode times size cols
D=C:/Users/chinm/Downloads/BlackWaterModels/R113_button; B="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe"; rm -rf $D/o_$1
"$B" -b $D/marty_m6_copy.blend -P $D/scene.py -- $D/o_$1 $2 $3 $4 > $D/$1.log 2>&1; grep -E "^T |^   cap|Error|line [0-9]+, in" $D/$1.log | cut -c1-190
n=$(ls $D/o_$1/*.png 2>/dev/null | wc -l); [ $n -gt 0 ] && ffmpeg -v error -y -pattern_type glob -i "$D/o_$1/*.png" -vf "tile=$5x$(( (n+$5-1)/$5 ))" -frames:v 1 $D/$1.jpg 2>/dev/null || { python - "$D" $1 $5 <<'P'
import sys,glob,subprocess
D,n,c=sys.argv[1:]; f=sorted(glob.glob(f'{D}/o_{n}/*.png'))
if f:
    a=[]; [a.extend(['-i',x]) for x in f]; c=min(int(c),len(f)); lay='|'.join(f"{'+'.join(['w0']*(i%c)) or 0}_{'+'.join(['h0']*(i//c)) or 0}" for i in range(len(f)))
    subprocess.run(['ffmpeg','-v','error','-y',*a,'-filter_complex',''.join(f'[{i}]' for i in range(len(f)))+f'xstack=inputs={len(f)}:layout={lay}:fill=black','-frames:v','1','-q:v','3',f'{D}/{n}.jpg'])
P
}; ls -la $D/$1.jpg | awk '{print $5,$9}'
