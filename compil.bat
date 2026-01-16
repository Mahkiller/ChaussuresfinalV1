@echo off
echo Compilation des fichiers Java...

cd src

javac -cp "C:\xampp\tomcat\lib\servlet-api.jar;../WEB-INF/lib/postgresql-42.7.8.jar;." *.java -d ../WEB-INF/classes

if %errorlevel% equ 0 (
    echo Compilation réussie!
) else (
    echo Erreur lors de la compilation!
    exit /b 1
)