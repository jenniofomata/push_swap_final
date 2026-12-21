/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   insert_rot.c                                       :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: mkohoute <mkohoute@student.42.fr>          +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/11/14 20:00:00 by jenofoma          #+#    #+#             */
/*   Updated: 2026/12/20 17:20:30 by mkohoute         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "push_swap.h"

int	ft_abs(int n)
{
	if (n < 0)
		return (-n);
	return (n);
}

void	apply_both(t_context *ctx, int *ta, int *tb)
{
	while (*ta > 0 && *tb > 0 && !ctx->ops_error)
	{
		exec(ctx, OP_RR);
		(*ta)--;
		(*tb)--;
	}
	while (*ta < 0 && *tb < 0 && !ctx->ops_error)
	{
		exec(ctx, OP_RRR);
		(*ta)++;
		(*tb)++;
	}
}

void	apply_rest(t_context *ctx, int ta, int tb)
{
	while (ta > 0 && !ctx->ops_error)
	{
		exec(ctx, OP_RA);
		ta--;
	}
	while (ta < 0 && !ctx->ops_error)
	{
		exec(ctx, OP_RRA);
		ta++;
	}
	while (tb > 0 && !ctx->ops_error)
	{
		exec(ctx, OP_RB);
		tb--;
	}
	while (tb < 0 && !ctx->ops_error)
	{
		exec(ctx, OP_RRB);
		tb++;
	}
}
