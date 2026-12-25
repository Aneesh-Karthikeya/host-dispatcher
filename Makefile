# HOST Dispatcher with Resource Management
#   make          build bin/host_dispatcher and bin/process_runner
#   make run      run the sample dispatch list (real-time, 1 tick per second)
#   make fast     run the sample without the 1-second delay (for debugging)
#   make test     build and run all module tests
#   make clean    remove build/ and bin/

CC      = gcc
CFLAGS  = -Wall -Wextra -std=c11 -pedantic -g -Iinclude

SRC_DIR   = src
TEST_DIR  = tests
BUILD_DIR = build
BIN_DIR   = bin

DATA = data/dispatchlist.txt

# Modules linked into the dispatcher (process_runner is a separate program)
MODULES = queue memory resources scheduler
OBJS    = $(addprefix $(BUILD_DIR)/,main.o dispatcher.o $(addsuffix .o,$(MODULES)))

DISPATCHER = $(BIN_DIR)/host_dispatcher
WORKER     = $(BIN_DIR)/process_runner
TESTS      = $(addprefix $(BIN_DIR)/,test_queue test_memory test_resources test_scheduler)

all: $(DISPATCHER) $(WORKER)

$(DISPATCHER): $(OBJS) | $(BIN_DIR)
	$(CC) $(CFLAGS) -o $@ $^

$(WORKER): $(SRC_DIR)/process_runner.c | $(BIN_DIR)
	$(CC) $(CFLAGS) -o $@ $<

$(BUILD_DIR)/%.o: $(SRC_DIR)/%.c | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Header dependencies
$(BUILD_DIR)/main.o:       include/dispatcher.h include/process.h
$(BUILD_DIR)/dispatcher.o: include/dispatcher.h include/process.h include/queue.h \
                           include/memory.h include/resources.h include/scheduler.h
$(BUILD_DIR)/queue.o:      include/queue.h include/process.h
$(BUILD_DIR)/memory.o:     include/memory.h
$(BUILD_DIR)/resources.o:  include/resources.h
$(BUILD_DIR)/scheduler.o:  include/scheduler.h include/queue.h include/process.h

# ---- Tests ----
$(BIN_DIR)/test_queue: $(TEST_DIR)/test_queue.c $(BUILD_DIR)/queue.o | $(BIN_DIR)
	$(CC) $(CFLAGS) -o $@ $^

$(BIN_DIR)/test_memory: $(TEST_DIR)/test_memory.c $(BUILD_DIR)/memory.o | $(BIN_DIR)
	$(CC) $(CFLAGS) -o $@ $^

$(BIN_DIR)/test_resources: $(TEST_DIR)/test_resources.c $(BUILD_DIR)/resources.o | $(BIN_DIR)
	$(CC) $(CFLAGS) -o $@ $^

$(BIN_DIR)/test_scheduler: $(TEST_DIR)/test_scheduler.c $(BUILD_DIR)/scheduler.o $(BUILD_DIR)/queue.o | $(BIN_DIR)
	$(CC) $(CFLAGS) -o $@ $^

test: all $(TESTS)
	./$(BIN_DIR)/test_queue $(DATA)
	./$(BIN_DIR)/test_memory
	./$(BIN_DIR)/test_resources
	cd $(BIN_DIR) && ./test_scheduler

# ---- Run ----
run: all
	./$(DISPATCHER) $(DATA) ./$(WORKER)

fast: all
	./$(DISPATCHER) $(DATA) ./$(WORKER) --fast

$(BUILD_DIR) $(BIN_DIR):
	mkdir -p $@

clean:
	rm -rf $(BUILD_DIR) $(BIN_DIR)

.PHONY: all test run fast clean
