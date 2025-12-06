#!/bin/bash

#Colours
greenColour="\e[0;32m\033[1m"
endColour="\033[0m\e[0m"
redColour="\e[0;31m\033[1m"
blueColour="\e[0;34m\033[1m"
yellowColour="\e[0;33m\033[1m"
purpleColour="\e[0;35m\033[1m"
turquoiseColour="\e[0;36m\033[1m"
grayColour="\e[0;37m\033[1m"

#Functions

function ctrl_c(){
tput cnorm 
 echo -e "${yellowColour}\n\n[!]${endColour} ${redColour}Saliendo...${endColour}"
  exit 1

}

function helpPanel (){

echo -e "\n${grayColour}Panel de ayuda $0 :${endColour} \n${turquoiseColour}Sintaxis-> -m \"Cantidad\" -s \"estrategia\"${purpleColour}\n-m)${endColour} ${yellowColour}Ingresar la cantidad de dinero a jugar${endColour}\n"
echo -e "${purpleColour}-s)${endColour} ${yellowColour}Ingresar la estrategia a usar (${greenColour}Martingala${endColour}${yellowColour}/${endColour}${greenColour}inverseLabrouchere${endColour}${yellowColour})${endColour}\n"

}

function martingala (){

  echo -e "${yellowColour}[*]${endColour} ${grayColour}Capital actual${endColour} ${blueColour}->${endColour} ${greenColour}\$$money${endColour}"
  echo -ne "${yellowColour}[*]${endColour} ${grayColour}Ingresa el monto de tu apuesta inicial: \$" && read apuesta_inicial

   if [ $apuesta_inicial -gt $money ] || [ $apuesta_inicial -le 0 ];then
     echo -e "${yellowColour}\n\nTu apuesta inicial NO VALIDA. Fuera de su rango de apuestas${endColour}"
     exit 0
   fi

  echo -ne "${yellowColour}[*]${endColour} ${grayColour}Ingresa a que quieres apostar continuamente${endColour} ${blueColour}(par/impar): " && read par_impar
  echo -ne "${yellowColour}[*]${endColour} ${grayColour}Apostaremos${endColour} ${greenColour}\$$apuesta_inicial${endColour} ${grayColour}y jugaremos${endColour}${greenColour} $par_impar${endColour}"

  backup_bet=$apuesta_inicial
  laps=0
  ganancia_max=0
  rachas_malas=""

  tput civis
  while true; do
   money=$(($money - $apuesta_inicial))
   #echo -e "\n\n${yellowColour}[*]${endColour}${grayColour}Acabas de apostar${endColour} ${greenColour}\$$apuesta_inicial${endColour}${grayColour} y ahora tienes${endColour}${greenColour} \$$money${endColour}"
   random_number="$(($RANDOM % 37))"
   #echo -e "${yellowColour}\n\n[*]${endClour} ${grayColour}Ha salido el numero${endColour} ${greenColour}$random_number${endColour}"
   
 if [ ! $money -lt 0 ];then
  if [ "$par_impar" == "par" ]; then 
    if [ "$(($random_number % 2))" -eq 0 ]; then
      if [ "$random_number" -eq 0 ]; then 
       # echo -e "\n${grayColour}Ha salido${endColour} ${redColour}$random_number${endColour}${grayColour}. ${endColur}${redColour}Has perdido!${endColour}"
        apuesta_inicial=$(($apuesta_inicial*2))
        rachas_malas+="$random_number "
        #echo -e "\n${grayColour}Ahora tienes${endColour} ${greenColour}\$$money${endColour}" 
     else
       #echo -e "\n${grayColour}El numero que ha salido es${endColour} ${greenColour}PAR${endColour}${grayColour}.${endColour} ${greenColour}Has GANADO!${endColour}"
       reward=$(($apuesta_inicial*2)) 
       #echo -e "\n${grayColour}Ganas un total de${endColour} ${greenColour}\$$reward${endColour}"
       money=$(($reward+$money))
       #echo -e "\n${grayColour}Ahora tienes${endColour} ${greenColour}\$$money${endColour}"
       apuesta_inicial=$backup_bet
       rachas_malas=""

       if [ "$money" -gt "$ganancia_max" ];then
          ganancia_max=$money
       fi

      fi

    else
     #echo -e "${redColour}\nHa salido IMPAR. Has perdido!${endColour}"
     apuesta_inicial=$(($apuesta_inicial*2))
     rachas_malas+="$random_number "
     #echo -e "\n${grayColour}Ahora tienes${endColour} ${greenColour}\$$money${endColour}"
    fi

  fi

#Numeros impares
    if [ "$par_impar" == "impar" ]; then
      if [ "$(($random_number % 2))" -ne 0 ]; then
       #echo -e "\n${grayColour}El numero que ha salido es $random_number ${endColour} ${greenColour}IMPAR${endColour}${grayColour}.${endColour} ${greenColour}Has GANADO!${endColour}"
       reward=$(($apuesta_inicial*2))
       #echo -e "\n${grayColour}Ganas un total de${endColour} ${greenColour}\$$reward${endColour}"
       money=$(($reward+$money))
       #echo -e "\n${grayColour}Ahora tienes${endColour} ${greenColour}\$$money${endColour}"
       apuesta_inicial=$backup_bet
       rachas_malas=""

       if [ "$money" -gt "$ganancia_max" ];then
          ganancia_max=$money
       fi

    else
     #echo -e "${redColour}\nHa salido PAR. Has perdido!${endColour}"
     apuesta_inicial=$(($apuesta_inicial*2))
     rachas_malas+="$random_number "
     #echo -e "\n${grayColour}Ahora tienes${endColour} ${greenColour}\$$money${endColour}"
    fi

   fi
 
 else 
  echo -e "${redColour}\n\nTe has quedado sin dinero!${endColour}"
  echo -e "${yellowColour}[*]${endClour} ${grayColour}Numero de apuestas realizadas:${endColour} ${greenColour}$laps${endColour}"
  echo -e "${yellowColour}[*]${endClour} ${grayColour}La mayor ganancia que se tuvo fue de:${endColour} ${greenColour}\$$ganancia_max${endColour}"
  echo -e "${yellowColour}[*]${endClour} ${grayColour}Listado de la ultima mala racha:${endColour} ${blueColour}$rachas_malas${endColour}"
  tput cnorm
  exit 0
 fi
 	
  let laps+=1
  done 
}


#InverseLabrouchere
function inverseLabrouchere () {

  echo -e "${yellowColour}[*]${endColour} ${grayColour}Capital actual${endColour} ${blueColour}->${endColour} ${greenColour}\$$money${endColour}"
  echo -ne "${yellowColour}[*]${endColour} ${grayColour}Ingresa a que quieres apostar continuamente${endColour} ${blueColour}(par/impar): " && read par_impar   

  declare -a my_sequence=(1 2 3 4)

 # echo -e "${yellowColour}[*]${endColour} ${grayColour}Comenzamos con la secuencia${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"

  bet=$((${my_sequence[0]}+${my_sequence[-1]}))
  jugadas_totales=0
  ganancia_max=0
  bet_to_renew=$(($money + 50))

  echo -e "${grayColour}El tope para renovar la secuencia se ha establecido por encima de los ${endColour}${greenColour}\$$bet_to_renew${endColour} "

tput civis
  while true; do
        money=$(($money - $bet))
    if [ $money -gt 0 ]; then
        

        echo -e "${yellowColour}[*]${endColour} ${grayColour}Apostaremos${endColour}${yellowColour} \$$bet${endColour}${grayColour} y nuestra secuencia inicial es -> ${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
      
       echo -e "\n${yellowColour}[*]${endColour}${grayColour} Capital actual: ${endColour}${greenColour} \$$money${endColour}"

       random_number="$(($RANDOM % 37))"
       echo -e "${yellowColour}\n\n[*]${endClour} ${grayColour}Ha salido el numero${endColour} ${greenColour}$random_number${endColour}"

        if [ "$par_impar" == "par" ];then
            if [ $(($random_number % 2)) -eq 0 ] && [ "$random_number" -ne 0 ]; then
                echo -e "${yellowColour}[*]${endColour}${grayColour}El numero que salio fue${endColour}${blueColour} PAR${endColour}${grayColour}.${endColour} ${greenColour}GANASTE!${endColour}"
                reward=$(($bet * 2))
                let money+=$reward
                echo -e "\n${yellowColour}[*]${endColour}${grayColour} Capital actual: ${endColour}${greenColour} \$$money${endColour}"
                
                if [ $money -gt $bet_to_renew ]; then
                    echo -e "${grayColour}Nuestro dinero ha superado el tope de${endColour}${greenColour} \$$bet_to_renew${endColour}"
                    let bet_to_renew+=50
                    my_sequence=(1 2 3 4)
                    echo -e "${grayColour}Ahora establecemos el tope en${endColour}${greenColour} \$$bet_to_renew ${endColour}${grayColour}y nuestra secuencia en${endColour}${blueColour} [${my_sequence[@]}]${endColour}"
                    bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                
                elif [ $money -lt $(($bet_to_renew - 100)) ];then
                    echo -e "${grayColour}Hemos alcanzado un minimo${endColour}${redColour} critico${endColour}${grayColour}, se procede a reajustar tope${endColour}"
                    bet_to_renew=$(($bet_to_renew-50))
                    echo -e "${grayColour}El tope se a renovado a${endColour} ${blueColour}->${endColour}${greenColour} $bet_to_renew${endColour}"

                    #Aqui va!
                     my_sequence+=($bet)
                     my_sequence=(${my_sequence[@]})

                    echo -e "${yellowColour}[*]${endColour}${grayColour}Nuestra nueva secuencia es ->${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                    
                    if [ "${#my_sequence[@]}" -ne 1 ] && [ "${#my_sequence}[@]" -ne 0 ]; then 
                        bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                
                    elif [ "${#my_sequence[@]}" -eq 1 ]; then
                        bet=${my_sequence[0]}
                    
                    else
                      echo -e "${redColour}Has perdido la secuencia!${endColour}"
                      my_sequence=(1 2 3 4)
                      echo -e "${grayColour}Restableciendo la secuencia a${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                      bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                    fi


                    #hasta aqui
                else
                my_sequence+=($bet)
                my_sequence=(${my_sequence[@]})

                echo -e "${yellowColour}[*]${endColour}${grayColour}Nuestra nueva secuencia es ->${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
               
                if [ "${#my_sequence[@]}" -ne 1 ] && [ "${#my_sequence}[@]" -ne 0 ]; then 
                    bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                
                    elif [ "${#my_sequence[@]}" -eq 1 ]; then
                        bet=${my_sequence[0]}

                fi
                fi
            elif [ "$random_number" -eq 0 ];then
              echo -e "${yellowColour}[*]${endColour}${grayColour}El numero que salio fue${endColour}${blueColour} $random_number${endColour}${grayColour}.${endColour} ${redColour}PERDISTE!${endColour}"
        
              unset my_sequence[0]
              unset my_sequence[-1] 2>/dev/null

              my_sequence=(${my_sequence[@]})

              echo -e "${yellowColour}[*]${endColour}${grayColour}Nuestra nueva secuencia es ->${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                
              if [ "${#my_sequence[@]}" -gt 1 ]; then 
                    bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                    
                    elif [ "${#my_sequence[@]}" -eq 1 ]; then
                        bet=${my_sequence[0]}

                    else
                      echo -e "${redColour}Has perdido la secuencia!${endColour}"
                      my_sequence=(1 2 3 4)
                      echo -e "${grayColour}Restableciendo la secuencia a${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                      bet=$((${my_sequence[0]}+${my_sequence[-1]}))
               fi      


          else
              echo -e "${yellowColour}[*]${endColour}${grayColour}El numero que salio fue${endColour}${blueColour} IMPAR${endColour}${grayColour}.${endColour} ${redColour}PERDISTE!${endColour}"

              unset my_sequence[0]
              unset my_sequence[-1] 2>/dev/null

              my_sequence=(${my_sequence[@]})

              echo -e "${yellowColour}[*]${endColour}${grayColour}Nuestra nueva secuencia es ->${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                
              if [ "${#my_sequence[@]}" -gt 1 ]; then 
                    bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                    
                    elif [ "${#my_sequence[@]}" -eq 1 ]; then
                        bet=${my_sequence[0]}

                    else
                      echo -e "${redColour}Has perdido la secuencia!${endColour}"
                      my_sequence=(1 2 3 4)
                      echo -e "${grayColour}Restableciendo la secuencia a${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                      bet=$((${my_sequence[0]}+${my_sequence[-1]}))
               fi
            fi
        fi

        if [ "$par_impar" == "impar" ];then
            if [ $(($random_number % 2)) -ne 0 ] && [ "$random_number" -ne 0 ]; then
                echo -e "${yellowColour}[*]${endColour}${grayColour}El numero que salio fue${endColour}${blueColour} IMPAR${endColour}${grayColour}.${endColour} ${greenColour}GANASTE!${endColour}"
                reward=$(($bet * 2))
                let money+=$reward
                echo -e "\n${yellowColour}[*]${endColour}${grayColour} Capital actual: ${endColour}${greenColour} \$$money${endColour}"
                
                if [ $money -gt $bet_to_renew ]; then
                    echo -e "${grayColour}Nuestro dinero ha superado el tope de${endColour}${greenColour} \$$bet_to_renew${endColour}"
                    let bet_to_renew+=50
                    my_sequence=(1 2 3 4)
                    echo -e "${grayColour}Ahora establecemos el tope en${endColour}${greenColour} \$$bet_to_renew ${endColour}${grayColour}y nuestra secuencia en${endColour}${blueColour} [${my_sequence[@]}]${endColour}"
                    bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                
                elif [ $money -lt $(($bet_to_renew - 100)) ];then
                    echo -e "${grayColour}Hemos alcanzado un minimo${endColour}${redColour} critico${endColour}${grayColour}, se procede a reajustar tope${endColour}"
                    bet_to_renew=$(($bet_to_renew-50))
                    echo -e "${grayColour}El tope se a renovado a${endColour} ${blueColour}->${endColour}${greenColour} $bet_to_renew${endColour}"

                    #Aqui va!
                     my_sequence+=($bet)
                     my_sequence=(${my_sequence[@]})

                    echo -e "${yellowColour}[*]${endColour}${grayColour}Nuestra nueva secuencia es ->${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                    
                    if [ "${#my_sequence[@]}" -ne 1 ] && [ "${#my_sequence}[@]" -ne 0 ]; then 
                        bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                
                    elif [ "${#my_sequence[@]}" -eq 1 ]; then
                        bet=${my_sequence[0]}
                    
                    else
                      echo -e "${redColour}Has perdido la secuencia!${endColour}"
                      my_sequence=(1 2 3 4)
                      echo -e "${grayColour}Restableciendo la secuencia a${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                      bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                    fi


                    #hasta aqui
                else
                my_sequence+=($bet)
                my_sequence=(${my_sequence[@]})

                echo -e "${yellowColour}[*]${endColour}${grayColour}Nuestra nueva secuencia es ->${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
               
                if [ "${#my_sequence[@]}" -ne 1 ] && [ "${#my_sequence}[@]" -ne 0 ]; then 
                    bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                
                    elif [ "${#my_sequence[@]}" -eq 1 ]; then
                        bet=${my_sequence[0]}

                fi
                fi
            elif [ "$random_number" -eq 0 ];then
              echo -e "${yellowColour}[*]${endColour}${grayColour}El numero que salio fue${endColour}${blueColour} $random_number${endColour}${grayColour}.${endColour} ${redColour}PERDISTE!${endColour}"
        
              unset my_sequence[0]
              unset my_sequence[-1] 2>/dev/null

              my_sequence=(${my_sequence[@]})

              echo -e "${yellowColour}[*]${endColour}${grayColour}Nuestra nueva secuencia es ->${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                
              if [ "${#my_sequence[@]}" -gt 1 ]; then 
                    bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                    
                    elif [ "${#my_sequence[@]}" -eq 1 ]; then
                        bet=${my_sequence[0]}

                    else
                      echo -e "${redColour}Has perdido la secuencia!${endColour}"
                      my_sequence=(1 2 3 4)
                      echo -e "${grayColour}Restableciendo la secuencia a${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                      bet=$((${my_sequence[0]}+${my_sequence[-1]}))
               fi      


          else
              echo -e "${yellowColour}[*]${endColour}${grayColour}El numero que salio fue${endColour}${blueColour} PAR${endColour}${grayColour}.${endColour} ${redColour}PERDISTE!${endColour}"

              unset my_sequence[0]
              unset my_sequence[-1] 2>/dev/null

              my_sequence=(${my_sequence[@]})

              echo -e "${yellowColour}[*]${endColour}${grayColour}Nuestra nueva secuencia es ->${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                
              if [ "${#my_sequence[@]}" -gt 1 ]; then 
                    bet=$((${my_sequence[0]}+${my_sequence[-1]}))
                    
                    elif [ "${#my_sequence[@]}" -eq 1 ]; then
                        bet=${my_sequence[0]}

                    else
                      echo -e "${redColour}Has perdido la secuencia!${endColour}"
                      my_sequence=(1 2 3 4)
                      echo -e "${grayColour}Restableciendo la secuencia a${endColour} ${greenColour}[${my_sequence[@]}]${endColour}"
                      bet=$((${my_sequence[0]}+${my_sequence[-1]}))
               fi
            fi
        fi

    if [ $money -gt $ganancia_max ];then
        ganancia_max=$money
    fi
    
    let jugadas_totales+=1
    
    else
        echo -e "${redColour}\n\nTe has quedado sin dinero!${endColour}"
        echo -e "${yellowColour}[!]${endColour}${grayColour}Total de jugadas:${endColour} ${greenColour}$jugadas_totales${endColour}"
        echo -e "${yellowColour}[*]${endClour} ${grayColour}La mayor ganancia que se tuvo fue de:${endColour} ${greenColour}\$$ganancia_max${endColour}"
        tput cnorm; exit 0
    fi    
   # sleep 0.5 
  done

tput cnorm
}

#endFunctions

#Ctrl_C
trap ctrl_c INT

#shift $((OPTIND-1))

if [ "$#" -eq 0 ];then
   helpPanel
fi

while getopts "m:s:h" arg; do
 case $arg in
  m)money="$OPTARG";;
  s)strategy="$OPTARG";;
  h)helpPanel;;
 esac

done

    if [ "$money" ] && [ "$strategy" ]; then
       if [ "$strategy" == "martingala" ]; then
          martingala
            
      elif [ "$strategy" == "inverseLabrouchere" ]; then
          inverseLabrouchere

       else 
        echo -e "${yellowColour}[!]${endColour}${redColour}La tecnica introducida no existe! ${endColour}"
       fi

    #else
     # helpPanel
    fi

tput cnorm
