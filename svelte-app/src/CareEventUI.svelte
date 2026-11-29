<script>
  import { onMount } from 'svelte';
  import { loadPlantCareWasm } from './plant-care-wasm.js';

  // CareEvent UI state
  let showCareForm = false;
  let careEvents = [];
  let plants = [
    { id: 'plant-1', name: 'Snake Plant' },
    { id: 'plant-2', name: 'Pothos' },
    { id: 'plant-3', name: 'Fiddle Leaf Fig' }
  ];

  // Form state
  let selectedPlantId = 'plant-1';
  let eventType = 'watering';
  let notes = '';
  let soilMoistureBefore = null;
  let soilMoistureAfter = null;
  let environmentalConditions = {
    temperatureCelsius: null,
    humidityPercent: null
  };

  let errorMessage = '';

  // Event type descriptions
  const eventTypeDescriptions = {
    watering: 'Watering',
    fertilizing: 'Fertilizing',
    repotting: 'Repotting',
    pruning: 'Pruning',
    leafCleaning: 'Leaf Cleaning',
    pestTreatment: 'Pest Treatment',
    soilCheck: 'Soil Check'
  };

  const moistureLevelDescriptions = {
    'bone-dry': 'Bone-dry',
    'very-dry': 'Very dry',
    'slightly-dry': 'Slightly dry',
    moderate: 'Moderately moist',
    'slightly-wet': 'Slightly wet',
    wet: 'Wet',
    saturated: 'Saturated'
  };

  // Load sample care data - in a real app, this would come from the WASM backend
  onMount(() => {
    // Simulate loading existing care events (in a real app, these would be loaded via WASM)
    careEvents = [
      {
        id: 'event-1',
        plantId: 'plant-1',
        eventType: 'watering',
        timestamp: new Date('2024-01-15'),
        notes: 'Watered with distilled water',
        soilMoistureBefore: 'slightly-dry',
        soilMoistureAfter: 'moderate'
      },
      {
        id: 'event-2',
        plantId: 'plant-1',
        eventType: 'soilCheck',
        timestamp: new Date('2024-01-10'),
        notes: 'Soil was dry, but plant looked healthy',
        soilMoistureBefore: 'slightly-dry'
      }
    ];
  });

  function handleCreateEvent() {
    // In a real implementation, this would call the WASM backend to create an event
    console.log('Creating care event:', {
      plantId: selectedPlantId,
      eventType: eventType,
      notes: notes,
      soilMoistureBefore: soilMoistureBefore,
      soilMoistureAfter: soilMoistureAfter,
      environmentalConditions: environmentalConditions
    });

    // For demo purposes, just show success and reset form
    alert('Care event created successfully!');

    // Reset form
    showCareForm = false;
    notes = '';
    soilMoistureBefore = null;
    soilMoistureAfter = null;
  }

  function getPlantName(plantId) {
    const plant = plants.find(p => p.id === plantId);
    return plant ? plant.name : 'Unknown Plant';
  }

  function formatDate(date) {
    return new Date(date).toLocaleString();
  }

  function getEventIcon(eventType) {
    const icons = {
      watering: '💧',
      fertilizing: '🌱',
      repotting: '🏠',
      pruning: '✂️',
      leafCleaning: '🍃',
      pestTreatment: '🪲',
      soilCheck: '🌱'
    };
    return icons[eventType] || '📅';
  }
</script>

<main class="shell layout care-event-ui">
  <div>
    <section class="intro">
      <p class="kicker">Care History</p>
      <h1>Plant Care Events</h1>
      <p>Track all your plant care activities including watering, fertilizing, and maintenance.</p>
    </section>

    <div class="actions">
      <button class="action" on:click={() => showCareForm = true}>
        + Add New Care Event
      </button>
    </div>

    {#if showCareForm}
      <form class="care-event-form">
        <h2>Add Care Event</h2>

        <div class="form-group">
          <label for="plant">Plant</label>
          <select id="plant" name="plant" bind:value={selectedPlantId}>
            {#each plants as plant}
              <option value={plant.id}>{plant.name}</option>
            {/each}
          </select>
        </div>

        <div class="form-group">
          <label for="eventType">Event Type</label>
          <select id="eventType" name="eventType" bind:value={eventType}>
            {#each Object.keys(eventTypeDescriptions) as type}
              <option value={type}>{eventTypeDescriptions[type]}</option>
            {/each}
          </select>
        </div>

        <div class="form-group">
          <label for="notes">Notes</label>
          <textarea
            id="notes"
            name="notes"
            bind:value={notes}
            placeholder="Additional details about this care event..."
          ></textarea>
        </div>

        <div class="form-group">
          <label>Soil Moisture (Before)</label>
          <select name="soilMoistureBefore" bind:value={soilMoistureBefore}>
            <option value="">Not measured</option>
            {#each Object.keys(moistureLevelDescriptions) as level}
              <option value={level}>{moistureLevelDescriptions[level]}</option>
            {/each}
          </select>
        </div>

        <div class="form-group">
          <label>Soil Moisture (After)</label>
          <select name="soilMoistureAfter" bind:value={soilMoistureAfter}>
            <option value="">Not measured</option>
            {#each Object.keys(moistureLevelDescriptions) as level}
              <option value={level}>{moistureLevelDescriptions[level]}</option>
            {/each}
          </select>
        </div>

        <div class="form-group">
          <label>Environmental Conditions</label>
          <div class="env-conditions">
            <div>
              <label for="temperature">Temperature (°C)</label>
              <input type="number" id="temperature" name="temperature" bind:value={environmentalConditions.temperatureCelsius} />
            </div>
            <div>
              <label for="humidity">Humidity (%)</label>
              <input type="number" id="humidity" name="humidity" bind:value={environmentalConditions.humidityPercent} />
            </div>
          </div>
        </div>

        <div class="form-actions">
          <button type="button" class="secondary" on:click={() => showCareForm = false}>
            Cancel
          </button>
          <button type="button" class="action" on:click={handleCreateEvent}>
            Save Event
          </button>
        </div>
      </form>
    {/if}

    <section class="care-history">
      <h2>Recent Care Events</h2>

      {#if careEvents.length > 0}
        <div class="event-list">
          {#each careEvents.sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp)) as event}
            <div class="care-event">
              <div class="event-header">
                <span class="event-icon">{getEventIcon(event.eventType)}</span>
                <div>
                  <h3>{eventTypeDescriptions[event.eventType] || event.eventType}</h3>
                  <p class="event-plant">{getPlantName(event.plantId)}</p>
                </div>
              </div>

              <div class="event-details">
                <p class="timestamp">{formatDate(event.timestamp)}</p>

                {#if event.notes}
                  <div class="notes">
                    <strong>Notes:</strong> {event.notes}
                  </div>
                {/if}

                {#if event.soilMoistureBefore || event.soilMoistureAfter}
                  <div class="moisture">
                    {#if event.soilMoistureBefore}
                      <p><strong>Soil Before:</strong> {moistureLevelDescriptions[event.soilMoistureBefore] || 'Not measured'}</p>
                    {/if}
                    {#if event.soilMoistureAfter}
                      <p><strong>Soil After:</strong> {moistureLevelDescriptions[event.soilMoistureAfter] || 'Not measured'}</p>
                    {/if}
                  </div>
                {/if}

                {#if event.environmentalConditions?.temperatureCelsius || event.environmentalConditions?.humidityPercent}
                  <div class="environment">
                    {#if event.environmentalConditions.temperatureCelsius}
                      <p><strong>Temperature:</strong> {event.environmentalConditions.temperatureCelsius}°C</p>
                    {/if}
                    {#if event.environmentalConditions.humidityPercent}
                      <p><strong>Humidity:</strong> {event.environmentalConditions.humidityPercent}%</p>
                    {/if}
                  </div>
                {/if}
              </div>
            </div>
          {/each}
        </div>
      {:else}
        <p class="no-events">No care events recorded yet. Add your first plant care event!</p>
      {/if}
    </section>
  </div>
</main>

<style>
.care-event-ui {
  max-width: 800px;
  margin: 0 auto;
}

.care-event-ui .shell {
  padding-top: 2rem;
}

.actions {
  margin-bottom: 2rem;
}

.care-event-form {
  background: #f8f9fa;
  border-radius: 8px;
  padding: 1.5rem;
  margin-bottom: 2rem;
}

.care-event-form h2 {
  margin-top: 0;
  margin-bottom: 1rem;
}

.form-group {
  margin-bottom: 1.5rem;
}

.form-group label {
  display: block;
  margin-bottom: 0.5rem;
  font-weight: 600;
}

.form-group select,
.form-group textarea,
.form-group input {
  width: 100%;
  padding: 0.5rem;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-family: inherit;
}

.env-conditions {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 1rem;
}

.form-actions {
  display: flex;
  gap: 0.5rem;
  justify-content: flex-end;
}

.care-event {
  background: white;
  border: 1px solid #eee;
  border-radius: 8px;
  margin-bottom: 1rem;
  overflow: hidden;
}

.event-header {
  display: flex;
  align-items: center;
  padding: 1rem;
  background: #f8f9fa;
}

.event-icon {
  font-size: 1.5rem;
  margin-right: 0.75rem;
}

.event-header h3 {
  margin: 0;
  font-size: 1.1rem;
}

.event-plant {
  margin: 0;
  color: #666;
  font-size: 0.9rem;
}

.event-details {
  padding: 1rem;
}

.timestamp {
  color: #666;
  font-size: 0.9rem;
  margin-bottom: 0.5rem;
}

.notes {
  background: #e8f4ff;
  padding: 0.75rem;
  border-radius: 4px;
  margin-bottom: 1rem;
}

.moisture,
.environment {
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}

.moisture p,
.environment p {
  margin: 0;
  flex: 1 1 auto;
  min-width: 200px;
}

.event-list {
  margin-top: 1rem;
}

.no-events {
  text-align: center;
  padding: 2rem;
  color: #666;
}

@media (max-width: 768px) {
  .env-conditions {
    grid-template-columns: 1fr;
  }

  .form-actions {
    flex-direction: column;
  }
}
</style>