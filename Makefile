# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Makefile                                           :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: me <me@student.42.fr>                      +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/18 02:55:05 by me                #+#    #+#              #
#    Updated: 2026/12/18 03:28:54 by me               ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

SRC	=	boot.s blink.c

BUILD	=	.build/

LD_SCRIPT	=	linker_script.ld

OBJ = $(patsubst %.s,$(BUILD)%.o,$(patsubst %.c,$(BUILD)%.o,$(SRC)))

ELF	=	$(BUILD)blink.elf

CC	=	xtensa-esp32-elf-gcc 

BIN	=	blink.bin

FLAGS	=	-Wall -Wextra -Werror -MMD -MP

DEPS	=	$(OBJ:.o=.d)

all: $(ELF) $(BIN)

$(BUILD):
	@mkdir -p $@

$(BUILD)%.o: %.s
	@mkdir -p $(dir $@)
	$(CC) $(FLAGS) -c $< -o $@

$(BUILD)%.o: %.c
	@mkdir -p $(dir $@)
	$(CC) $(FLAGS) -c $< -o $@

$(ELF):	$(OBJ) $(LD_SCRIPT)
	$(CC) -nostartfiles -T $(LD_SCRIPT) $(OBJ) -o $@

$(BIN):	$(ELF)
	esptool --chip esp32 elf2image --flash-mode dout --flash-size 4MB $^ -o $@

flash: $(BIN)
	esptool --chip esp32 --port /dev/ttyUSB0 --baud 115200 write-flash 0x1000 $<

clean:
	rm -rf $(BUILD)

fclean: clean
	rm $(BIN)

re: fclean all

.PHONY:	all re clean fclean flash

-include $(DEPS)