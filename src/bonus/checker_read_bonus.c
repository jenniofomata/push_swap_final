/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   checker_read_bonus.c                               :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: mkohoute <mkohoute@student.42.fr>          +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/11/19 10:05:12 by mkohoute          #+#    #+#             */
/*   Updated: 2026/12/20 17:19:59 by mkohoute         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include <stdlib.h>
#include <unistd.h>
#include "push_swap.h"
#include "checker_bonus.h"

static int	append_op(t_context *ctx, t_operation op)
{
	if (ctx->ops_size == ctx->ops_cap)
	{
		if (!op_realloc(ctx))
			return (0);
	}
	ctx->ops[ctx->ops_size++] = op;
	return (1);
}

static int	parse_line(t_context *ctx, char *line, size_t len)
{
	t_operation	op;

	if (len < 2 || len > 3)
		return (0);
	line[len] = '\0';
	if (!get_operation(line, &op))
		return (0);
	return (append_op(ctx, op));
}

static int	feed_char(t_context *ctx, char *line, size_t *len, char c)
{
	if (c == '\n')
	{
		if (!parse_line(ctx, line, *len))
			return (0);
		*len = 0;
		return (1);
	}
	if (*len == 3)
		return (0);
	line[(*len)++] = c;
	return (1);
}

int	checker_read(t_context *ctx)
{
	char	line[4];
	char	c;
	size_t	len;
	ssize_t	r;

	len = 0;
	while (1)
	{
		r = read(0, &c, 1);
		if (r < 0)
			return (0);
		if (r == 0)
			break ;
		if (!feed_char(ctx, line, &len, c))
			return (0);
	}
	return (len == 0);
}
