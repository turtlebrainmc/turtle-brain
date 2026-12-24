#!/bin/bash
# Seed hunt for Turtle Brain Season 1: flat plains with forest nearby.
# Runs on the turtlebrain mini PC. Results in ~/seedhunt.log; stops at the first good seed.
cd ~/server
LOG=~/seedhunt.log
m(){ tmux send-keys -t mc "$1" Enter; }
last(){ grep -v RCON logs/latest.log | grep "$1" | tail -1; }
for i in $(seq 1 14); do
  SEED=$(( (RANDOM << 30) ^ (RANDOM << 15) ^ RANDOM ))
  sudo systemctl stop minecraft
  rm -rf world && mkdir world && cp -r ~/s1-carry/datapacks ~/s1-carry/computercraft world/
  sed -i "s/^level-seed=.*/level-seed=$SEED/" server.properties
  sudo systemctl start minecraft
  for t in $(seq 1 60); do sleep 3; grep -q "Done (" logs/latest.log 2>/dev/null && break; done
  sleep 3
  m "locate biome minecraft:plains"; sleep 6
  P=$(last "nearest minecraft:plains" | grep -oE '\[-?[0-9]+, -?[0-9]+, -?[0-9]+\]' | tr -d '[],')
  [ -z "$P" ] && { echo "$SEED no plains" >> $LOG; continue; }
  set -- $P; PX=$1; PZ=$3
  DIST=$(( (PX<0?-PX:PX) + (PZ<0?-PZ:PZ) ))
  [ $DIST -gt 400 ] && { echo "$SEED plains too far ($PX,$PZ)" >> $LOG; continue; }
  m "forceload add $((PX-48)) $((PZ-48)) $((PX+48)) $((PZ+48))"; sleep 25
  m "kill @e[type=marker,tag=h]"
  for dx in -24 -16 -8 0 8 16 24; do for dz in -24 -16 -8 0 8 16 24; do
    m "execute positioned $((PX+dx)) 0 $((PZ+dz)) positioned over motion_blocking_no_leaves run summon marker ~ ~ ~ {Tags:[\"h\"]}"
  done; done
  sleep 2; MARK=$(wc -l < logs/latest.log)
  m "execute as @e[type=marker,tag=h] run data get entity @s Pos[1]"; sleep 3
  HS=$(tail -n +$MARK logs/latest.log | grep -v RCON | grep "has the following entity data" | grep -oE '[0-9]+\.[0-9]+d$' | tr -d d)
  m "kill @e[type=marker,tag=h]"
  read MIN MAX N <<< $(echo "$HS" | awk 'NF{v=int($1); if(min==""||v<min)min=v; if(v>max)max=v; n++} END{print min, max, n}')
  m "execute positioned $PX 70 $PZ run locate biome minecraft:forest"; sleep 5
  F=$(last "nearest minecraft:forest" | grep -oE '\([0-9]+ blocks away\)' | grep -oE '[0-9]+')
  echo "$SEED plains=($PX,$PZ) dist=$DIST heights=$MIN..$MAX n=$N forest=${F}" >> $LOG
  if [ -n "$MIN" ] && [ $N -ge 40 ] && [ $((MAX-MIN)) -le 4 ] && [ $MIN -ge 64 ] && [ -n "$F" ] && [ $F -le 90 ]; then
    echo "GOOD $SEED $PX $PZ $MIN" >> $LOG; exit 0
  fi
  m "forceload remove all"
done
echo "NONE" >> $LOG
