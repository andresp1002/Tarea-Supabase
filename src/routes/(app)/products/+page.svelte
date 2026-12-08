<script lang="ts">
	import { onMount } from 'svelte';
	import supabase from '#lib/supabase.ts';

	const CATEGORIES = ['Electrónica', 'Ropa', 'Hogar', 'Alimentos', 'Deportes', 'Otros'];

	type Product = {
		id: string;
		name: string;
		description: string;
		price: number;
		stock: number;
		category: string;
		created_at: string;
	};

	let name = $state('');
	let description = $state('');
	let price = $state<number | null>(null);
	let stock = $state<number | null>(null);
	let category = $state('');

	let fieldErrors = $state<Record<string, string>>({});
	let errorMessage = $state('');
	let successMessage = $state('');
	let saving = $state(false);

	let products = $state<Product[]>([]);
	let loadingList = $state(true);

	function getMessage(err: unknown) {
		if (err && typeof err === 'object' && 'message' in err) return String(err.message);
		return 'Ocurrió un error inesperado.';
	}

	function validate() {
		const errors: Record<string, string> = {};

		if (!name.trim()) errors.name = 'El nombre es obligatorio.';
		if (!description.trim()) errors.description = 'La descripción es obligatoria.';
		if (price === null || !(price > 0)) errors.price = 'El precio debe ser mayor que cero.';
		if (stock === null || !Number.isInteger(stock) || stock < 0)
			errors.stock = 'El stock debe ser un número entero no negativo.';
		if (!category) errors.category = 'Selecciona una categoría.';

		return errors;
	}

	function resetForm() {
		name = '';
		description = '';
		price = null;
		stock = null;
		category = '';
		fieldErrors = {};
	}

	async function loadProducts() {
		loadingList = true;
		try {
			const { data, error } = await supabase
				.from('products')
				.select('*')
				.order('created_at', { ascending: false });

			if (error) throw error;
			products = data ?? [];
		} catch (err) {
			errorMessage = `No se pudieron cargar los productos: ${getMessage(err)}`;
		} finally {
			loadingList = false;
		}
	}

	async function handleSubmit(event: SubmitEvent) {
		event.preventDefault();
		errorMessage = '';
		successMessage = '';

		fieldErrors = validate();
		if (Object.keys(fieldErrors).length > 0) return;

		saving = true;
		try {
			// El user_id sale de la sesión autenticada, nunca del formulario.
			const {
				data: { user },
				error: userError
			} = await supabase.auth.getUser();

			if (userError || !user) {
				throw new Error('No hay una sesión activa. Inicia sesión nuevamente.');
			}

			const { error } = await supabase.from('products').insert({
				name: name.trim(),
				description: description.trim(),
				price,
				stock,
				category,
				user_id: user.id
			});

			if (error) throw error;

			successMessage = 'Producto registrado correctamente.';
			resetForm();
			await loadProducts();
		} catch (err) {
			errorMessage = `No se pudo registrar el producto: ${getMessage(err)}`;
		} finally {
			saving = false;
		}
	}

	const money = new Intl.NumberFormat('es-EC', { style: 'currency', currency: 'USD' });

	function formatDate(value: string) {
		return new Date(value).toLocaleString('es-EC', { dateStyle: 'medium', timeStyle: 'short' });
	}

	onMount(loadProducts);
</script>

<svelte:head>
	<title>Productos</title>
</svelte:head>

<main class="bg-light min-vh-100 py-4">
	<div class="container">
		<div class="mb-4">
			<h1 class="h3 fw-bold mb-1">Gestión de productos</h1>
			<p class="text-secondary mb-0">Registra productos y consulta los que has creado.</p>
		</div>

		<div class="row g-4">
			<div class="col-lg-5">
				<div class="card shadow-sm border-0">
					<div class="card-body p-4">
						<h2 class="h5 mb-3">Nuevo producto</h2>

						<form onsubmit={handleSubmit} novalidate>
							<div class="mb-3">
								<label for="name" class="form-label">Nombre</label>
								<input
									id="name"
									type="text"
									class="form-control"
									class:is-invalid={fieldErrors.name}
									bind:value={name}
									placeholder="Ej. Teclado mecánico"
								/>
								<div class="invalid-feedback">{fieldErrors.name}</div>
							</div>

							<div class="mb-3">
								<label for="description" class="form-label">Descripción</label>
								<textarea
									id="description"
									rows="3"
									class="form-control"
									class:is-invalid={fieldErrors.description}
									bind:value={description}
									placeholder="Describe el producto"
								></textarea>
								<div class="invalid-feedback">{fieldErrors.description}</div>
							</div>

							<div class="row">
								<div class="col-sm-6 mb-3">
									<label for="price" class="form-label">Precio</label>
									<div class="input-group has-validation">
										<span class="input-group-text">$</span>
										<input
											id="price"
											type="number"
											step="0.01"
											class="form-control"
											class:is-invalid={fieldErrors.price}
											bind:value={price}
											placeholder="0.00"
										/>
										<div class="invalid-feedback">{fieldErrors.price}</div>
									</div>
								</div>

								<div class="col-sm-6 mb-3">
									<label for="stock" class="form-label">Stock</label>
									<input
										id="stock"
										type="number"
										step="1"
										class="form-control"
										class:is-invalid={fieldErrors.stock}
										bind:value={stock}
										placeholder="0"
									/>
									<div class="invalid-feedback">{fieldErrors.stock}</div>
								</div>
							</div>

							<div class="mb-3">
								<label for="category" class="form-label">Categoría</label>
								<select
									id="category"
									class="form-select"
									class:is-invalid={fieldErrors.category}
									bind:value={category}
								>
									<option value="" disabled>Selecciona una categoría</option>
									{#each CATEGORIES as item (item)}
										<option value={item}>{item}</option>
									{/each}
								</select>
								<div class="invalid-feedback">{fieldErrors.category}</div>
							</div>

							{#if errorMessage}
								<div class="alert alert-danger py-2" role="alert">{errorMessage}</div>
							{/if}
							{#if successMessage}
								<div class="alert alert-success py-2" role="status">{successMessage}</div>
							{/if}

							<button type="submit" class="btn btn-success w-100" disabled={saving}>
								{#if saving}
									<span class="spinner-border spinner-border-sm me-2" aria-hidden="true"></span>
									Guardando...
								{:else}
									Guardar producto
								{/if}
							</button>
						</form>
					</div>
				</div>
			</div>

			<div class="col-lg-7">
				<div class="card shadow-sm border-0">
					<div class="card-body p-4">
						<h2 class="h5 mb-3">Mis productos</h2>

						{#if loadingList}
							<p class="text-secondary mb-0">Cargando...</p>
						{:else if products.length === 0}
							<p class="text-secondary mb-0">Todavía no has registrado productos.</p>
						{:else}
							<div class="table-responsive">
								<table class="table table-hover align-middle mb-0">
									<thead>
										<tr>
											<th>Nombre</th>
											<th>Categoría</th>
											<th class="text-end">Precio</th>
											<th class="text-end">Stock</th>
											<th>Creado</th>
										</tr>
									</thead>
									<tbody>
										{#each products as product (product.id)}
											<tr>
												<td>
													<div class="fw-semibold">{product.name}</div>
													<div class="small text-secondary">{product.description}</div>
												</td>
												<td><span class="badge text-bg-secondary">{product.category}</span></td>
												<td class="text-end">{money.format(product.price)}</td>
												<td class="text-end">{product.stock}</td>
												<td class="small text-secondary">{formatDate(product.created_at)}</td>
											</tr>
										{/each}
									</tbody>
								</table>
							</div>
						{/if}
					</div>
				</div>
			</div>
		</div>
	</div>
</main>
