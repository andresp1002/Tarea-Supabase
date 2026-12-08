<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import supabase from '#lib/supabase.ts';
	import Navbar from '#lib/components/Navbar.svelte';
	import type { LayoutProps } from './$types';

	let { children }: LayoutProps = $props();

	let userEmail = $state('');
	let ready = $state(false);

	// Guard de sesión: las páginas de este grupo solo se muestran con un usuario autenticado.
	onMount(() => {
		supabase.auth.getSession().then(({ data }) => {
			if (!data.session) {
				goto('/login');
				return;
			}
			userEmail = data.session.user.email ?? '';
			ready = true;
		});

		const { data: listener } = supabase.auth.onAuthStateChange((event) => {
			if (event === 'SIGNED_OUT') {
				ready = false;
				goto('/login');
			}
		});

		return () => listener.subscription.unsubscribe();
	});
</script>

{#if ready}
	<Navbar email={userEmail} />
	{@render children()}
{:else}
	<div class="d-flex justify-content-center align-items-center min-vh-100">
		<div class="spinner-border text-success" role="status">
			<span class="visually-hidden">Verificando sesión...</span>
		</div>
	</div>
{/if}
