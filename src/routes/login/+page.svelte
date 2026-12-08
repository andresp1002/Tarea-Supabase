<script lang="ts">
	import { goto } from '$app/navigation';
	import supabase from '#lib/supabase.ts';

	let email = $state('');
	let password = $state('');
	let showPassword = $state(false);
	let loading = $state(false);
	let errorMessage = $state('');
	let showToast = $state(false);

	async function handleSubmit(event: SubmitEvent) {
		event.preventDefault();
		errorMessage = '';
		showToast = false;
		loading = true;

		try {
			const { error } = await supabase.auth.signInWithPassword({
				email: email.trim(),
				password
			});

			if (error) {
				errorMessage =
					error.message === 'Invalid login credentials'
						? 'Correo o contraseña incorrectos.'
						: error.message;
				return;
			}

			showToast = true;
			setTimeout(() => goto('/products'), 1500);
		} catch {
			errorMessage = 'Ocurrió un error inesperado al conectar con Supabase.';
		} finally {
			loading = false;
		}
	}
</script>

<svelte:head>
	<title>Iniciar sesión</title>
</svelte:head>

{#if showToast}
	<div class="toast-container position-fixed top-0 end-0 p-3">
		<div class="toast show align-items-center text-bg-success border-0" role="status">
			<div class="d-flex">
				<div class="toast-body fw-medium">✓ ¡Sesión iniciada correctamente!</div>
			</div>
		</div>
	</div>
{/if}

<main class="auth-bg min-vh-100 d-flex align-items-center justify-content-center p-3">
	<div class="card auth-card border-0 shadow-lg rounded-4">
		<div class="card-body p-4 p-sm-5">
			<h1 class="h3 fw-bold text-center mb-1">Bienvenido</h1>
			<p class="text-secondary text-center mb-4">Inicia sesión</p>

			<form onsubmit={handleSubmit}>
				<div class="mb-3">
					<label for="email" class="form-label">Correo electrónico</label>
					<input
						id="email"
						type="email"
						class="form-control"
						bind:value={email}
						placeholder="tu@correo.com"
						autocomplete="email"
						required
					/>
				</div>

				<div class="mb-3">
					<label for="password" class="form-label">Contraseña</label>
					<div class="input-group">
						<input
							id="password"
							type={showPassword ? 'text' : 'password'}
							class="form-control"
							bind:value={password}
							placeholder="••••••••"
							autocomplete="current-password"
							minlength="6"
							required
						/>
						<button
							type="button"
							class="btn btn-outline-secondary"
							onclick={() => (showPassword = !showPassword)}
							aria-label={showPassword ? 'Ocultar contraseña' : 'Mostrar contraseña'}
						>
							{showPassword ? 'Ocultar' : 'Mostrar'}
						</button>
					</div>
				</div>

				<div class="d-flex justify-content-between align-items-center mb-3 small">
					<div class="form-check">
						<input id="remember" type="checkbox" class="form-check-input" />
						<label for="remember" class="form-check-label">Recordarme</label>
					</div>
					<a href="/forgot-password" class="link-success text-decoration-none">
						¿Olvidaste tu contraseña?
					</a>
				</div>

				{#if errorMessage}
					<div class="alert alert-danger py-2" role="alert">{errorMessage}</div>
				{/if}

				<button type="submit" class="btn btn-success w-100 py-2" disabled={loading}>
					{#if loading}
						<span class="spinner-border spinner-border-sm me-2" aria-hidden="true"></span>
						Ingresando...
					{:else}
						Iniciar sesión
					{/if}
				</button>
			</form>

			<p class="text-center text-secondary mt-4 mb-0 small">
				¿No tienes cuenta?
				<a href="/register" class="link-success fw-semibold text-decoration-none">Regístrate</a>
			</p>
		</div>
	</div>
</main>

<style>
	.auth-bg {
		background:
			radial-gradient(circle at 20% 20%, rgba(62, 207, 142, 0.18), transparent 45%),
			radial-gradient(circle at 80% 80%, rgba(99, 102, 241, 0.18), transparent 45%), #0f172a;
	}

	.auth-card {
		width: 100%;
		max-width: 400px;
	}
</style>
