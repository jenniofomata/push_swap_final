/* ************************************************************************** */
/*                                                                            */
/*                                                        :::      ::::::::   */
/*   parser.c                                           :+:      :+:    :+:   */
/*                                                    +:+ +:+         +:+     */
/*   By: mkohoute <mkohoute@student.42.fr>          +#+  +:+       +#+        */
/*                                                +#+#+#+#+#+   +#+           */
/*   Created: 2026/11/17 02:50:43 by mkohoute          #+#    #+#             */
/*   Updated: 2026/12/20 17:20:57 by mkohoute         ###   ########.fr       */
/*                                                                            */
/* ************************************************************************** */

#include "push_swap.h"
#include "utils.h"
#include <stdlib.h>
#include <limits.h>

static t_parse_status	parse_int(const char **s, int *n)
{
	long	res;
	int		sign;

	sign = 1;
	if (**s == '+' || **s == '-')
	{
		if (**s == '-')
			sign = -1;
		(*s)++;
	}
	if (!is_digit(**s))
		return (PARSE_ERROR);
	res = 0;
	while (is_digit(**s))
	{
		res = res * 10 + (**s - '0');
		if (res * sign > INT_MAX || res * sign < INT_MIN)
			return (PARSE_ERROR);
		(*s)++;
	}
	if (**s && !is_space(**s))
		return (PARSE_ERROR);
	*n = (int)(res * sign);
	return (PARSE_OK);
}

static t_parse_status	parse_arg(const char *s, t_args *args)
{
	int	n;

	while (is_space(*s))
		s++;
	if (!*s)
		return (PARSE_ERROR);
	while (*s)
	{
		while (is_space(*s))
			s++;
		if (!*s)
			break ;
		if (parse_int(&s, &n) == PARSE_ERROR || args->pos >= args->size)
			return (PARSE_ERROR);
		args->array[args->pos] = n;
		args->pos++;
	}
	return (PARSE_OK);
}

static t_parse_status	parse_flag(const char *s, t_args *args)
{
	int	strat;

	if (!ft_strcmp(s, "--bench"))
	{
		if (args->is_bench)
			return (PARSE_ERROR);
		args->is_bench = 1;
		return (PARSE_OK);
	}
	if (args->is_strategy_set)
		return (PARSE_ERROR);
	strat = -1;
	if (!ft_strcmp(s, "--simple"))
		strat = S_SIMPLE;
	else if (!ft_strcmp(s, "--medium"))
		strat = S_MEDIUM;
	else if (!ft_strcmp(s, "--complex"))
		strat = S_COMPLEX;
	else if (!ft_strcmp(s, "--adaptive"))
		strat = S_ADAPTIVE;
	if (strat < 0)
		return (PARSE_ERROR);
	args->parsed_strategy = strat;
	args->is_strategy_set = 1;
	return (PARSE_OK);
}

t_parse_status	init_args(int ac, char **av, t_args *args)
{
	args->array = NULL;
	args->pos = 0;
	args->is_bench = 0;
	args->is_strategy_set = 0;
	args->parsed_strategy = S_ADAPTIVE;
	args->size = count_capacity(ac, av);
	if (args->size == 0)
		return (PARSE_OK);
	if (args->size > (size_t)-1 / sizeof(*args->array))
		return (PARSE_ERROR);
	args->array = malloc(sizeof(*args->array) * args->size);
	if (!args->array)
		return (PARSE_ERROR);
	return (PARSE_OK);
}

int	parse_args(int ac, char **av, t_args *args, t_parse_options options)
{
	int				i;
	t_parse_status	status;

	if (init_args(ac, av, args) == PARSE_ERROR)
		return (0);
	status = PARSE_OK;
	i = 0;
	while (++i < ac)
	{
		if (options == O_PARSE_FLAGS)
		{
			status = parse_flag(av[i], args);
			if (status == PARSE_OK)
				continue ;
		}
		status = parse_arg(av[i], args);
		if (status != PARSE_OK)
			break ;
	}
	if (status == PARSE_OK
		&& check_duplicates(args->array, args->pos) == PARSE_OK)
		return (1);
	free(args->array);
	args->array = NULL;
	return (0);
}
