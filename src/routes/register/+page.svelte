<script lang="ts">
	import { goto } from '$app/navigation';
	import supabase from '#lib/supabase.ts';

	let email = $state('');
	let password = $state('');
	let confirmPassword = $state('');
	let showPassword = $state(false);
	let loading = $state(false);
	let errorMessage = $state('');
	let toastMessage = $state('');

	async function handleSubmit(event: SubmitEvent) {
		event.preventDefault();
		errorMessage = '';
		toastMessage = '';

		if (password !== confirmPassword) {
			errorMessage = 'Las contraseñas no coinciden.';
			return;
		}

		loading = true;

		try {
			const { data, error } = await supabase.auth.signUp({ email: email.trim(), password });

			if (error) {
				errorMessage = error.message.includes('already registered')
					? 'Este correo ya está registrado.'
					: error.message;
				return;
			}

			// Con "Confirm email" desactivado, signUp deja una sesión abierta.
			// La cerramos para que el usuario inicie sesión desde el login.
			if (data.session) {
				await supabase.auth.signOut();
				toastMessage = '¡Cuenta creada correctamente!';
			} else {
				toastMessage = 'Cuenta creada. Revisa tu correo para confirmarla.';
			}

			email = '';
			password = '';
			confirmPassword = '';

			setTimeout(() => goto('/login'), 1500);
		} catch {
			errorMessage = 'Ocurrió un error inesperado al conectar con Supabase.';
		} finally {
			loading = false;
		}
	}
</script>

<svelte:head>
	<title>Registro</title>
</svelte:head>

{#if toastMessage}
	<div class="toast-container position-fixed top-0 end-0 p-3">
		<div class="toast show align-items-center text-bg-success border-0" role="status">
			<div class="d-flex">
				<div class="toast-body fw-medium">✓ {toastMessage}</div>
			</div>
		</div>
	</div>
{/if}

<main class="auth-bg min-vh-100 d-flex align-items-center justify-content-center p-3">
	<div class="card auth-card border-0 shadow-lg rounded-4">
		<div class="card-body p-4 p-sm-5">
			<h1 class="h3 fw-bold text-center mb-1">Crea tu cuenta</h1>
			<p class="text-secondary text-center mb-4">Regístrate</p>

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
							placeholder="Mínimo 6 caracteres"
							autocomplete="new-password"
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

				<div class="mb-3">
					<label for="confirm" class="form-label">Confirmar contraseña</label>
					<input
						id="confirm"
						type={showPassword ? 'text' : 'password'}
						class="form-control"
						bind:value={confirmPassword}
						placeholder="Repite tu contraseña"
						autocomplete="new-password"
						minlength="6"
						required
					/>
				</div>

				{#if errorMessage}
					<div class="alert alert-danger py-2" role="alert">{errorMessage}</div>
				{/if}

				<button type="submit" class="btn btn-success w-100 py-2" disabled={loading}>
					{#if loading}
						<span class="spinner-border spinner-border-sm me-2" aria-hidden="true"></span>
						Creando cuenta...
					{:else}
						Registrarme
					{/if}
				</button>
			</form>

			<p class="text-center text-secondary mt-4 mb-0 small">
				¿Ya tienes cuenta?
				<a href="/login" class="link-success fw-semibold text-decoration-none">Inicia sesión</a>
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
