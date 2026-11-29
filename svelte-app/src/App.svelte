<script>
  import { onMount } from 'svelte';
  import { loadRecommendations } from './plant-care-wasm.js';
  import snakePlantPhoto from './root-ritual-snake-plant.jpg';
  import './root-ritual.css';

  const moistureLabels = {
    'bone-dry': 'Bone-dry',
    'very-dry': 'Very dry',
    'slightly-dry': 'Slightly dry',
    moderate: 'Moderately moist',
    'slightly-wet': 'Slightly wet',
    wet: 'Wet',
    saturated: 'Saturated',
  };
  const readings = Object.values(moistureLabels);

  let recommend;
  let status = 'Loading the plant-care engine…';
  let result;
  let species = 'snake-plant';
  let moisture = 3;

  // Navigation state
  let activeTab = 'recommendation';

  $: reading = readings[moisture];
  $: currentLabel = result && moistureLabels[result.currentMoisture];
  $: targetLabel = result && moistureLabels[result.targetMoisture];
  $: message = result && describeRecommendation(result);

  function describeRecommendation(recommendation) {
    if (recommendation.needsWaterNow) return 'The soil is below this plant’s moisture target.';
    if (recommendation.currentMoisture === recommendation.targetMoisture) {
      return 'The soil is at this plant’s moisture target.';
    }
    return 'The soil is above this plant’s moisture target.';
  }

  onMount(async () => {
    try {
      recommend = await loadRecommendations(`${import.meta.env.BASE_URL}PlantCareCoreWasm.wasm`);
      getRecommendation();
    } catch (error) {
      status = `Could not load the plant-care engine. ${error.message}`;
      console.error('Error loading WASM:', error);
    }
  });

  function getRecommendation() {
    try {
      result = recommend(species, moisture);
      status = '';
    } catch (error) {
      status = error.message;
    }
  }
</script>

<header class="shell masthead">
  <div class="brand"><span class="mark" aria-hidden="true">✦</span>Root Ritual</div>
  <span class="kicker">Plant care</span>
</header>

<div class="tab-navigation">
  <button
    class="{activeTab === 'recommendation' ? 'active' : ''}"
    on:click={() => activeTab = 'recommendation'}>Watering Recommendation</button>
  <button
    class="{activeTab === 'care' ? 'active' : ''}"
    on:click={() => activeTab = 'care'}>Care Events</button>
</div>

{#if activeTab === 'recommendation'}
  <main class="shell layout">
    <div>
      <section class="intro">
        <p class="kicker">Soil moisture check</p>
        <h1>The watering ritual.</h1>
        <p>Adjust the soil moisture dial and get recommendations for plant care based on your readings.</p>
      </section>

      <form id="recommendation-form" class="controls" on:submit|preventDefault={getRecommendation}>
        <label for="species">
          Species:
          <span class="reading">{species}</span>
        </label>
        <select id="species" name="species" bind:value={species}>
          <option value="snake-plant">Snake Plant</option>
          <option value="pothos">Pothos</option>
          <option value="ficus">Fiddle‑leaf Fig</option>
          <option value="fern">Boston Fern</option>
        </select>
      </form>

      <label for="moisture">
        Soil Moisture:
        <span class="reading">{reading}</span>
      </label>

      <div class="moisture">
        <div class="label-row">
          <label for="moisture">Current soil moisture</label>
          <output class="reading" for="moisture">{moisture} · {reading}</output>
        </div>
        <input
          id="moisture"
          name="moisture"
          type="range"
          min="0"
          max="6"
          bind:value={moisture}
          aria-valuetext={reading}
          style="--position: {moisture / 6 * 100}%"
        />
        <div class="scale"><span>Bone-dry</span><span>Saturated</span></div>
      </div>

      <button class="action" type="submit" form="recommendation-form" disabled={!recommend}>Get recommendation</button>
      <p class="status" role="status">{status}</p>
    </div>

    <section class="result" aria-labelledby="result-label">
      <div class="dial">
        <span class="star" aria-hidden="true">✧</span>
        <figure class="photo">
          <img src={snakePlantPhoto} alt="Snake plant in a terracotta pot" />
        </figure>
        <span class="star" aria-hidden="true">✦</span>
      </div>
      <div aria-live="polite" aria-atomic="true">
        <p class="kicker" id="result-label">Watering recommendation</p>
        {#if result}
          <h2 id="decision">{result.needsWaterNow ? 'Water this plant.' : 'Hold off on watering.'}</h2>
          <p class="message">{message}</p>
          <dl class="readout">
            <div><dt>Soil reading</dt><dd>{currentLabel}</dd></div>
            <div><dt>Plant target</dt><dd>{targetLabel}</dd></div>
            <div><dt>Confidence</dt><dd>{Math.round(result.confidence * 100)}%</dd></div>
          </dl>
          <p class="confidence-note">Based on this reading. No watering history recorded.</p>
        {:else}
          <h2>Check your soil.</h2>
          <p class="message">Your watering recommendation will appear here.</p>
        {/if}
      </div>
    </section>
  </main>
{:else if activeTab === 'care'}
  <svelte:component this={import('./CareEventUI.svelte')} />
{/if}

<style>
  .status {
    color: red;
  }

  .tab-navigation {
    display: flex;
    border-bottom: 1px solid #eee;
    margin-top: 1rem;
  }

  .tab-navigation button {
    padding: 0.75rem 1.25rem;
    background: none;
    border: none;
    cursor: pointer;
    font-family: inherit;
  }

  .tab-navigation button.active {
    border-bottom: 2px solid #007bff;
    font-weight: bold;
  }
</style>
