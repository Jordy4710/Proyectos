#!/bin/bash

#Colours
orangeColour="\e[38;5;214m]"
greenColour="\e[0;32m\033[1m"
endColour="\033[0m\e[0m"
redColour="\e[0;31m\033[1m"
blueColour="\e[0;34m\033[1m"
yellowColour="\e[0;33m\033[1m"
purpleColour="\e[0;35m\033[1m"
turquoiseColour="\e[0;36m\033[1m"
grayColour="\e[0;37m\033[1m"

#variable Globales
main_url="https://htbmachines.github.io/bundle.js"

function  ctrl_c(){
echo -e "\n\n${redColour} Saliendo...${endColour}\n"
tput cnorm && exit 1

}

#Ctrl_C
trap ctrl_c INT

function check_js_beatutify(){
  # Detectar js-beautify
if ! command -v js-beautify >/dev/null 2>&1; then
    echo -e "${yellowColour}[!]${endColour} ${redColour}js-beautify no está instalado. Intentando instalarlo...${endColour}"

    # Si hay npm
    if command -v npm >/dev/null 2>&1; then
        npm install -g js-beautify || {
            echo "${yellowColour}[X]${endColour} ${redColour}Error instalando con npm${endColour}"
            exit 1
        }
    # Si hay pip
    elif command -v pip3 >/dev/null 2>&1; then
        pip3 install jsbeautifier || {
            echo "${yellowColour}[X]${endColour} ${redColour}Error instalando con pip3${endColour}"
            exit 1
        }
    else
        echo "${yellowColour}[X]${endColour} ${redColour}No tienes npm ni pip3. No se puede instalar.${endColour}"
        exit 1
    fi
fi

JSB="js-beautify"
  
}

function helpPanel(){
echo -e "\n${yellowColour}Uso: ${endColour}\n\n"
echo -e "\t${purpleColour}u)${endColour} ${grayColour}Actualizar archivos necesarios${endColour}\n"
echo -e "\t${purpleColour}m)${endColour} ${grayColour}Buscar por nombre de la maquina${endColour}\n"
echo -e "\t${purpleColour}i)${endColour} ${grayColour}Buscar por IP${endColour}\n"
echo -e "\t${purpleColour}d)${endColour} ${grayColour}Buscar por dificultad de la maquina${endColour}\n"
echo -e "\t${purpleColour}o)${endColour} ${grayColour}Buscar por el sistema operativo${endColour}\n"
echo -e "\t${purpleColour}s)${endColour} ${grayColour}Buscar por skill${endColour}\n"
echo -e "\t${purpleColour}y)${endColour} ${grayColour}Obtener enlace de Youtube de una maquina${endColour}\n"
echo -e "\t${purpleColour}h)${endColour} ${grayColour}Mostrar el panel de ayuda${endColour}\n"
}

function searchMachine (){
machineName="$1"
validation="$(cat bundle.js | awk "/name: \"$machineName\"/, /resuelta:/"|grep -vE "id:|sku:|resuelta:"|tr -d '"'|tr -d ','|sed 's/^ *//')"

if [ "$validation" ]; then
echo -e "${grayColour}Listando las propiedades de la maquina${endColour} ${yellowColour} $machineName:\n ${endColour}"
echo -e "${greenColour}"
cat bundle.js | awk "/name: \"$machineName\"/, /resuelta:/"|grep -vE "id:|sku:|resuelta:"|tr -d '"'|tr -d ','|sed 's/^ *//'
echo -e "${endColour}"

else
echo -e "${redColour}Maquina no existente!${endColour}"

fi

}

function updateFiles (){
  tput civis

if [ ! -f bundle.js ]; then
   echo -e "\n${turquoiseColour}Descargando archivos necesarios...${endColour}"
   curl -s $main_url > bundle.js
   js-beautify bundle.js | sponge bundle.js
   echo -e "\n${turquoiseColour}Descarga completa!${endColour}"

else
   echo -e "${redColour}Comprobando si hay actulizaciones...\n${endColour}"
   curl -s $main_url > bundle_temp.js
   js-beautify bundle_temp.js | sponge bundle_temp.js
   id_bundle_temp=$(md5sum bundle_temp.js | awk '{print $1}')
   id_bundle=$(md5sum bundle.js | awk '{print $1}')

   if [ "$id_bundle_temp" == "$id_bundle" ]; then
    rm bundle_temp.js
    echo -e "${greenColour}No hay actualizaciones${endColour}"
   else
    echo -e "${blueColour}Se encontraron nuevas actualizaciones!\nDescargando archivos...${endColour}"
    rm bundle.js && mv bundle_temp.js bundle.js
    echo -e "\n\n${greenColour}Actualizacion exitosa!${endColour}"

   fi

  
fi
tput cnorm
}

function searchIp (){
   IpAddress="$1"
   machineName="$(cat bundle.js|grep "ip: \"$IpAddress\"" -B 3| grep "name: "|awk 'NF{print $NF}'|tr -d '"'|tr -d ',')"
  
  if [ "$machineName" ];then
   echo -e "${grayColour}La maquina correspondiente a la IP${endColour} ${greenColour} $IpAddress ${endColour} ${grayColour}es la${endColour} ${greenColour} $machineName ${endColour}"

  else
  echo -e "${redColour}Maquina no existente!${endColour}"

  fi 

}

function getYoutubeLink(){
nameMachine="$1"
youtubeLink="$(cat bundle.js| awk "/name: \"$nameMachine\"/,/youtube:/"|grep "youtube:"|awk 'NF{print $NF}'|tr -d '"'|tr -d ',')"

if [ "$youtubeLink" ]; then
   echo -e "${grayColour}El link de YouTube de la resolucion de la maquina${endColour} ${greenColour} $machineName ${endColour} ${grayColour} es ${endColour} ${greenColour} $youtubeLink ${endColour}"

else
 echo -e "No se encontro ningun link para la maquina $machineName, verificar nombre."

fi

}

function searchDificulty (){
dificulty="$1"
validation="$(cat bundle.js| grep "dificultad: \"$dificulty\"" -B 5|grep "name: "|awk 'NF{print $NF}'|tr -d '"'|tr -d ','|column)"

if [ "$validation" ] && [ "$dificulty" == "Fácil" ]; then
   echo -e "${grayColour}Maquinas con dificultad${endColour} ${greenColour}$dificulty${endColour}${grayColour}:${endColour} \n"
   echo -e "${blueColour}"
   cat bundle.js| grep "dificultad: \"$dificulty\"" -B 5|grep "name: "|awk 'NF{print $NF}'|tr -d '"'|tr -d ','|column
   echo -e "${endColour}"

elif [ "$validation" ] && [ "$dificulty" == "Media" ]; then
   echo -e "${grayColour}Maquinas con dificultad${endColour} ${yellowColour}$dificulty${endColour}${grayColour}:${endColour} \n"
   echo -e "${blueColour}"
   cat bundle.js| grep "dificultad: \"$dificulty\"" -B 5|grep "name: "|awk 'NF{print $NF}'|tr -d '"'|tr -d ','|column
   echo -e "${endColour}"

elif [ "$validation" ] && [ "$dificulty" == "Difícil" ]; then
   echo -e "${grayColour}Maquinas con dificultad${endColour} ${purpleColour}$dificulty${endColour}${grayColour}:${endColour}\n"
   echo -e "${blueColour}"
   cat bundle.js| grep "dificultad: \"$dificulty\"" -B 5|grep "name: "|awk 'NF{print $NF}'|tr -d '"'|tr -d ','|column
   echo -e "${endColour}"

elif [ "$validation" ] && [ "$dificulty" == "Insane" ]; then
   echo -e "${grayColour}Maquinas con dificultad${endColour} ${redColour}$dificulty${endColour}${grayColour}:${endColour} \n"
   echo -e "${blueColour}"
   cat bundle.js| grep "dificultad: \"$dificulty\"" -B 5|grep "name: "|awk 'NF{print $NF}'|tr -d '"'|tr -d ','|column
   echo -e "${endColour}"

else
  echo -e "${redColour}No se encontraron maquinas con la dificultad${endColour} ${yellowColour}$dificulty${endColour}"

fi


}

function searchOS (){
os="$1"
validation="$(cat bundle.js| grep "so: \"$os\"" -B 5| grep "name: "|awk 'NF{print $NF}'|tr -d '"'|tr -d ','|column)"

if [ "$validation" ]; then 
   echo -e "${grayColour}Maquinas con el sistema operativo${endColour} ${greenColour}$os${endColour}${grayColour}:${endColour}\n"
   echo -e "${blueColour}"
   cat bundle.js| grep "so: \"$os\"" -B 5| grep "name: "|awk 'NF{print $NF}'|tr -d '"'|tr -d ','|column
   echo -e "${endColour}"
else
  echo -e "${redColour}No se encontraron maquinas con el sistema operativo $os!${endColour}"

fi


}

function searchSystemAndDificult(){
dif="$1"
os="$2"
verification="$(cat bundle.js | grep "dificultad: \"$dif\"" -C 5|grep "so: \"$os\"" -B 5 |grep "name: "| awk 'NF{print $NF}'|tr -d ','|tr -d '"'|column)"

if [ "$verification" ]; then 
   echo -e "${grayColour}Mostrando maquinas con la dificultad${endColour} ${greenColour}$dif${endColour} ${grayColour}y sistema operativo${endColour} ${greenColour}$os${endColour}${grayColour}:${endColour} \n"
   echo -e "${blueColour}"
   cat bundle.js | grep "dificultad: \"$dif\"" -C 5|grep "so: \"$os\"" -B 5 |grep "name: "| awk 'NF{print $NF}'|tr -d ','|tr -d '"'|column
   echo -e "${endColour}"

else 
   echo -e "${redColour}Error! Verificar datos${endColour}\n"

fi

}

function searchSkills (){
  skill="$1"
  validation="$(cat bundle.js | grep  "skills: " -B 6| grep "$skill" -iB 8 | grep "name: "| awk 'NF{print $NF}'| tr -d ','| tr -d '"'|column)"

  if [ "$validation" ];then
    echo -e "${grayColour}Maquinas con la skill ${endColour}${greenColour}$skill${endColour} ${grayColour}:${endColour}\n"
    echo -e "${blueColor}"
    cat bundle.js | grep  "skills: " -B 6| grep "$skill" -iB 8 | grep "name: "| awk 'NF{print $NF}'| tr -d ','| tr -d '"'|column
    echo -e "${endColour}"
else
   echo -e "${redColour}No se encontraron maquinas con la Skill ${yellowColour}$skill${endColour}"
  fi
}

#Indicadores
declare -i parameter_Counter=0
declare -i dificult=0
declare -i systemO=0

while getopts "m:ui:y:d:o:s:h" arg; do
  case $arg in 
    m)machineName=$OPTARG; let parameter_Counter+=1;;
    u)let parameter_Counter+=2;;
    i)ipAddress=$OPTARG; let parameter_Counter+=3;;
    y)machineName=$OPTARG; let parameter_Counter+=4;;
    d)dificulty=$OPTARG;dificult=1; let parameter_Counter+=5;;
    o)os=$OPTARG;systemO=1; let parameter_Counter+=6;;
    s)skill="$OPTARG"; let parameter_Counter+=7;;
    h);; 
  esac
done

if [ $parameter_Counter -eq 1 ]; then
  searchMachine $machineName

elif [ $parameter_Counter -eq 2 ]; then
  updateFiles

elif [ $parameter_Counter -eq 3 ]; then
  searchIp $ipAddress

elif [ $parameter_Counter -eq 4 ]; then
   getYoutubeLink $machineName

elif [ $parameter_Counter -eq 5 ]; then
   searchDificulty $dificulty

elif [ $parameter_Counter -eq 6 ]; then
   searchOS $os

elif [ $dificult -eq 1 ] && [ $systemO -eq 1 ]; then
   searchSystemAndDificult $dificulty $os
 
elif [ $parameter_Counter -eq 7 ]; then
   searchSkills "$skill"

else
 helpPanel

fi
