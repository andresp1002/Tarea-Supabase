<script lang="ts">
	import { onMount } from 'svelte';
	import supabase from '#lib/supabase.ts';

	// Nombre de la tabla creada en Supabase (cámbialo si tu tabla se llama distinto)
	const TABLE = 'Post';

	type Post = {
		id: number;
		created_at: string;
		titulo: string;
		texto: string;
		email: string | null;
	};

	let posts = $state<Post[]>([]);
	let titulo = $state('');
	let texto = $state('');
	let email = $state('');
	let userEmail = '';
	let editingId = $state<number | null>(null);
	let saving = $state(false);
	let loadingList = $state(true);
	let errorMessage = $state('');
	let successMessage = $state('');

	async function loadPosts() {
		loadingList = true;
		const { data, error } = await supabase
			.from(TABLE)
			.select('*')
			.order('created_at', { ascending: false });

		loadingList = false;

		if (error) {
			errorMessage = `No se pudieron cargar los datos: ${error.message}`;
			return;
		}
		posts = data ?? [];
	}

	async function handleSubmit(event: SubmitEvent) {
		event.preventDefault();
		errorMessage = '';
		successMessage = '';
		saving = true;

		const values = { titulo, texto, email: email.trim() || null };

		if (editingId === null) {
			const { error } = await supabase.from(TABLE).insert(values);
			saving = false;

			if (error) {
				errorMessage = `No se pudo guardar: ${error.message}`;
				return;
			}
			successMessage = 'Datos guardados correctamente.';
		} else {
			// .select() devuelve las filas afectadas: si viene vacío, Supabase no permitió el cambio
			const { data, error } = await supabase
				.from(TABLE)
				.update(values)
				.eq('id', editingId)
				.select();
			saving = false;

			if (error || !data || data.length === 0) {
				errorMessage = `No se pudo actualizar: ${error?.message ?? 'sin permiso para editar este registro.'}`;
				return;
			}
			successMessage = 'Registro actualizado correctamente.';
		}

		resetForm();
		await loadPosts();
	}

	function resetForm() {
		editingId = null;
		titulo = '';
		texto = '';
		email = userEmail;
	}

	function startEdit(post: Post) {
		editingId = post.id;
		titulo = post.titulo;
		texto = post.texto;
		email = post.email ?? '';
		errorMessage = '';
		successMessage = '';
		window.scrollTo({ top: 0, behavior: 'smooth' });
	}

	function cancelEdit() {
		errorMessage = '';
		resetForm();
	}

	async function deletePost(post: Post) {
		if (!confirm(`¿Eliminar "${post.titulo}"? Esta acción no se puede deshacer.`)) return;

		errorMessage = '';
		successMessage = '';

		const { data, error } = await supabase.from(TABLE).delete().eq('id', post.id).select();

		if (error || !data || data.length === 0) {
			errorMessage = `No se pudo eliminar: ${error?.message ?? 'sin permiso para eliminar este registro.'}`;
			return;
		}

		if (editingId === post.id) resetForm();
		successMessage = 'Registro eliminado correctamente.';
		await loadPosts();
	}

	async function prefillEmail() {
		const { data } = await supabase.auth.getUser();
		if (data.user?.email) {
			userEmail = data.user.email;
			if (editingId === null) email = userEmail;
		}
	}

	function formatDate(value: string) {
		return new Date(value).toLocaleString('es-EC', { dateStyle: 'medium', timeStyle: 'short' });
	}

	onMount(() => {
		loadPosts();
		prefillEmail();
	});
</script>

<svelte:head>
	<title>Inicio</title>
</svelte:head>

<main>
	<header>
		<h1>Bienvenido</h1>
		<p>Registra nueva información y consulta lo que ya guardaste.</p>
	</header>

	<div class="layout">
		<section class="panel">
			<h2>{editingId === null ? 'Nuevo registro' : 'Editar registro'}</h2>

			<form onsubmit={handleSubmit}>
				<label>
					<span>Título</span>
					<input type="text" bind:value={titulo} placeholder="Escribe un título" required />
				</label>

				<label>
					<span>Texto</span>
					<textarea
						bind:value={texto}
						rows="5"
						placeholder="Escribe el contenido..."
						required
					></textarea>
				</label>

				<label>
					<span>Correo electrónico</span>
					<input type="email" bind:value={email} placeholder="tu@correo.com" required />
				</label>

				{#if errorMessage}
					<p class="alert error" role="alert">{errorMessage}</p>
				{/if}
				{#if successMessage}
					<p class="alert success" role="status">{successMessage}</p>
				{/if}

				<button type="submit" disabled={saving}>
					{#if saving}
						Guardando...
					{:else if editingId === null}
						Guardar
					{:else}
						Actualizar
					{/if}
				</button>

				{#if editingId !== null}
					<button type="button" class="secondary" onclick={cancelEdit}>Cancelar edición</button>
				{/if}
			</form>
		</section>

		<section class="panel">
			<h2>Registros guardados</h2>

			{#if loadingList}
				<p class="empty">Cargando...</p>
			{:else if posts.length === 0}
				<p class="empty">Todavía no hay registros.</p>
			{:else}
				<ul>
					{#each posts as post (post.id)}
						<li class="item" class:editing={post.id === editingId}>
							<div class="item-body">
								<h3>{post.titulo}</h3>
								<p>{post.texto}</p>
								<small>
									{#if post.email}{post.email} · {/if}{formatDate(post.created_at)}
								</small>
							</div>
							<div class="actions">
								<button type="button" class="small edit" onclick={() => startEdit(post)}>
									Editar
								</button>
								<button type="button" class="small delete" onclick={() => deletePost(post)}>
									Eliminar
								</button>
							</div>
						</li>
					{/each}
				</ul>
			{/if}
		</section>
	</div>
</main>

<style>
	:global(body) {
		margin: 0;
		font-family: system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif;
	}

	main {
		min-height: 100vh;
		box-sizing: border-box;
		padding: 2rem 1.5rem;
		background: #f8fafc;
		color: #0f172a;
	}

	header {
		max-width: 1000px;
		margin: 0 auto 1.75rem;
	}

	header h1 {
		margin: 0;
		font-size: 1.9rem;
	}

	header p {
		margin: 0.4rem 0 0;
		color: #64748b;
	}

	.layout {
		display: grid;
		grid-template-columns: minmax(0, 380px) minmax(0, 1fr);
		gap: 1.5rem;
		max-width: 1000px;
		margin: 0 auto;
		align-items: start;
	}

	@media (max-width: 800px) {
		.layout {
			grid-template-columns: 1fr;
		}
	}

	.panel {
		padding: 1.5rem;
		background: #fff;
		border: 1px solid #e2e8f0;
		border-radius: 16px;
		box-shadow: 0 4px 14px -6px rgba(15, 23, 42, 0.1);
	}

	.panel h2 {
		margin: 0 0 1.1rem;
		font-size: 1.15rem;
	}

	form {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	label {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		font-size: 0.875rem;
		font-weight: 500;
		color: #334155;
	}

	input,
	textarea {
		width: 100%;
		box-sizing: border-box;
		padding: 0.7rem 0.85rem;
		font: inherit;
		font-size: 1rem;
		color: #0f172a;
		background: #f8fafc;
		border: 1.5px solid #e2e8f0;
		border-radius: 10px;
		outline: none;
		resize: vertical;
		transition:
			border-color 0.15s,
			box-shadow 0.15s;
	}

	input:focus,
	textarea:focus {
		border-color: #3ecf8e;
		box-shadow: 0 0 0 3px rgba(62, 207, 142, 0.2);
		background: #fff;
	}

	button {
		padding: 0.8rem;
		font-size: 1rem;
		font-weight: 600;
		color: #fff;
		background: linear-gradient(135deg, #3ecf8e, #1f9d6b);
		border: none;
		border-radius: 10px;
		cursor: pointer;
		transition:
			box-shadow 0.15s,
			opacity 0.15s;
	}

	button:hover:not(:disabled) {
		box-shadow: 0 8px 20px -6px rgba(31, 157, 107, 0.6);
	}

	button:disabled {
		opacity: 0.7;
		cursor: not-allowed;
	}

	.alert {
		margin: 0;
		padding: 0.7rem 0.9rem;
		font-size: 0.875rem;
		border-radius: 10px;
	}

	.alert.error {
		color: #b91c1c;
		background: #fef2f2;
		border: 1px solid #fecaca;
	}

	.alert.success {
		color: #166534;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
	}

	ul {
		display: flex;
		flex-direction: column;
		gap: 0.9rem;
		margin: 0;
		padding: 0;
		list-style: none;
	}

	.item {
		display: flex;
		gap: 1rem;
		padding: 0.9rem;
		border: 1px solid #e2e8f0;
		border-radius: 12px;
	}

	.item.editing {
		border-color: #3ecf8e;
		background: #f0fdf4;
	}

	.item-body {
		flex: 1;
		min-width: 0;
	}

	.actions {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		flex-shrink: 0;
	}

	button.secondary {
		color: #334155;
		background: #fff;
		border: 1.5px solid #e2e8f0;
	}

	button.secondary:hover:not(:disabled) {
		background: #f8fafc;
		box-shadow: none;
	}

	button.small {
		padding: 0.4rem 0.8rem;
		font-size: 0.8rem;
		border-radius: 8px;
	}

	button.edit {
		color: #1f9d6b;
		background: #ecfdf5;
		border: 1px solid #a7f3d0;
	}

	button.delete {
		color: #b91c1c;
		background: #fef2f2;
		border: 1px solid #fecaca;
	}

	button.small:hover:not(:disabled) {
		box-shadow: none;
		filter: brightness(0.96);
	}

	.item-body h3 {
		margin: 0 0 0.3rem;
		font-size: 1.05rem;
	}

	.item-body p {
		margin: 0 0 0.5rem;
		color: #475569;
		white-space: pre-wrap;
		overflow-wrap: anywhere;
	}

	.item-body small {
		color: #94a3b8;
	}

	.empty {
		margin: 0;
		color: #94a3b8;
	}
</style>
