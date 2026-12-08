<script lang="ts">
	import { goto } from '$app/navigation';
	import { page } from '$app/state';
	import supabase from '#lib/supabase.ts';

	let { email = '' }: { email?: string } = $props();

	let menuOpen = $state(false);
	let loggingOut = $state(false);

	async function handleSignOut() {
		loggingOut = true;
		try {
			await supabase.auth.signOut();
			await goto('/login');
		} catch (err) {
			console.error('Error al cerrar sesión', err);
		} finally {
			loggingOut = false;
		}
	}
</script>

<nav class="navbar navbar-expand-lg bg-white border-bottom sticky-top">
	<div class="container">
		<a class="navbar-brand fw-bold" href="/products">Product Manager</a>

		<button
			class="navbar-toggler"
			type="button"
			aria-label="Abrir o cerrar menú"
			aria-expanded={menuOpen}
			onclick={() => (menuOpen = !menuOpen)}
		>
			<span class="navbar-toggler-icon"></span>
		</button>

		<div class="collapse navbar-collapse" class:show={menuOpen}>
			<ul class="navbar-nav me-auto">
				<li class="nav-item">
					<a
						class="nav-link"
						class:active={page.url.pathname.startsWith('/products')}
						href="/products"
					>
						Productos
					</a>
				</li>
				<li class="nav-item">
					<a class="nav-link" class:active={page.url.pathname.startsWith('/home')} href="/home">
						Posts
					</a>
				</li>
			</ul>

			<div class="d-flex flex-column flex-lg-row align-items-lg-center gap-2">
				{#if email}
					<span class="badge text-bg-light border fw-normal py-2">{email}</span>
				{/if}
				<button
					type="button"
					class="btn btn-outline-danger btn-sm"
					onclick={handleSignOut}
					disabled={loggingOut}
				>
					{loggingOut ? 'Saliendo...' : 'Cerrar sesión'}
				</button>
			</div>
		</div>
	</div>
</nav>
