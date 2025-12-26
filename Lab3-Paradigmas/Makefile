# Variables
JAVA=java
JAVAC=javac
JAR=jar
JAVA_VERSION=11

SRC_DIR=src
BIN_DIR=bin
LIB_DIR=lib
SPARK_DIR=spark-3.5.5-bin-hadoop3
MAIN_CLASS=FeedReaderMain

SOURCES=$(shell find $(SRC_DIR) -name "*.java")
CLASSPATH=$(LIB_DIR)/json.jar:$(SPARK_DIR)/jars/*

# Default target
all: compile

compile:
	@mkdir -p $(BIN_DIR)
	$(JAVAC) -source $(JAVA_VERSION) -target $(JAVA_VERSION) -cp "$(CLASSPATH)" -d $(BIN_DIR) $(SOURCES)

run: compile
	$(JAVA) -cp "$(BIN_DIR):$(CLASSPATH)" $(MAIN_CLASS) $(ARGS)

clean:
	@rm -rf $(BIN_DIR)/*

.PHONY: all compile run clean
