NAME		= push_swap
BONUS_NAME	= checker

CC			= cc
CFLAGS		= -Wall -Wextra -Werror
CPPFLAGS	= -I include
DEPFLAGS	= -MMD -MP

SRC_DIR		= src
OBJ_DIR		= obj

RM			= rm -f
RMDIR		= rm -rf

CORE_SRC = stack.c stack_ops.c normalize.c operations.c parser.c \
	core.c context.c output.c utils.c memory.c benchmark.c

PS_SRC = main.c dispatch.c simple.c medium.c complex.c \
	small.c insert.c insert_rot.c

BONUS_SRC = bonus/checker_bonus.c bonus/checker_read_bonus.c

CORE_OBJ	= $(addprefix $(OBJ_DIR)/, $(CORE_SRC:.c=.o))
PS_OBJ		= $(addprefix $(OBJ_DIR)/, $(PS_SRC:.c=.o))
BONUS_OBJ 	= $(addprefix $(OBJ_DIR)/, $(BONUS_SRC:.c=.o))

DEPS		= $(CORE_OBJ:.o=.d) \
			  $(PS_OBJ:.o=.d) \
			  $(BONUS_OBJ:.o=.d)

include config/colors.mk
include config/banners.mk

all: banner $(NAME)

banner:
	@printf "$$BANNER"

$(NAME): $(CORE_OBJ) $(PS_OBJ)
	@printf "$(C_CLEAR_LINE)$(C_YELLOW)$(C_BOLD)Linking: $(C_WHITE)%s$(C_RESET)\n" "$@"
	@$(CC) $(CFLAGS) $^ -o $@
	@printf "$(C_GREEN)$(C_BOLD)Push_swap built successfully!$(C_RESET)\n"

bonus: banner $(BONUS_NAME)

$(BONUS_NAME): $(CORE_OBJ) $(BONUS_OBJ)
	@printf "$(C_CLEAR_LINE)$(C_YELLOW)$(C_BOLD)Linking: $(C_WHITE)%s$(C_RESET)\n" "$@"
	@$(CC) $(CFLAGS) $^ -o $@
	@printf "$(C_GREEN)$(C_BOLD)Checker built successfully!$(C_RESET)\n"

$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c Makefile
	@mkdir -p $(dir $@)
	@printf "$(C_CLEAR_LINE)$(C_BLUE)  ›  Compiling: $(C_WHITE)$<...$(C_RESET)"
	@$(CC) $(CFLAGS) $(CPPFLAGS) $(DEPFLAGS) -c $< -o $@

clean:
	@$(RMDIR) $(OBJ_DIR)
	@printf "$(C_YELLOW)Object files cleaned.$(C_RESET)\n"

fclean: clean
	@$(RM) $(NAME) $(BONUS_NAME)
	@printf "$(C_RED)Executables removed.$(C_RESET)\n"

re: fclean all

help:
	@printf "$$USAGE"

debug: CFLAGS += -g -fsanitize=address,undefined
debug: fclean all

cdebug: CFLAGS += -g -fsanitize=address,undefined
cdebug: fclean bonus

-include $(DEPS)

.PHONY: all bonus clean fclean re banner help debug cdebug