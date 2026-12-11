cd ../1cplt-rascal
mvn clean
mvn package -Drascal.compile.skip -Drascal.tutor.skip -Drascal.test.skip -DskipTests
cp target/1cplt-rascal*.jar ../1cplt-vscode/dist/jars/1cplt.jar
cd -
