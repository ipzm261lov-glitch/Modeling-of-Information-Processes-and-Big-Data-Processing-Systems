import asyncio
from pyzeebe import ZeebeWorker, create_insecure_channel

# Демонстраційна "база" туристичних об'єктів
PLACES = {
    ("Львів", "museum"): ["Національний музей у Львові", "Музей Ідей", "Арсенал"],
    ("Львів", "restaurant"): ["Дім легенд", "Гасова лямпа", "Криївка"],
    ("Львів", "nature"): ["Високий Замок", "Стрийський парк"],
    ("Вінниця", "museum"): ["Музей Пирогова", "Музей-садиба Коцюбинського"],
    ("Вінниця", "nature"): ["Центральний парк", "Фонтан Рошен"],
}

def banner(title, *lines):
    print()
    print("================================")
    print(f" {title}")
    print("================================")
    for line in lines:
        print(line)
    print("================================")

# Service Task: search-attractions
async def search_attractions(destination, category):
    results = PLACES.get((destination, category), [])
    banner("SEARCH ATTRACTIONS WORKER",
           f"Destination: {destination}", f"Category: {category}",
           f"Found: {len(results)}")
    return {
        "results": results,
        "resultsCount": len(results),
        "topPlace": results[0] if results else "—",
    }

# Service Task: calculate-route
async def calculate_route(selectedPlaces, visitTime):
    stops = [p.strip() for p in selectedPlaces.replace("\n", ",").split(",") if p.strip()]
    distance = round(1.8 * max(len(stops) - 1, 0), 1)
    duration = len(stops) * 45 + max(len(stops) - 1, 0) * 10
    banner("CALCULATE ROUTE WORKER",
           f"Start time: {visitTime}", f"Stops: {stops}",
           f"Distance: {distance} km", f"Duration: {duration} min")
    return {"routeStops": stops, "routeDistanceKm": distance, "routeDurationMin": duration}

# Service Task: save-itinerary
async def save_itinerary(touristId, routeStops, routeDurationMin):
    itinerary_id = f"IT-{touristId}"
    banner("SAVE ITINERARY WORKER",
           f"Tourist: {touristId}", f"Itinerary ID: {itinerary_id}",
           f"Stops: {len(routeStops)}, duration: {routeDurationMin} min", "Status: SAVED")
    return {"itineraryId": itinerary_id, "itineraryStatus": "SAVED"}

# Service Task: save-feedback
async def save_feedback(touristId, rating, comment=""):
    banner("SAVE FEEDBACK WORKER",
           f"Tourist: {touristId}", f"Rating: {rating}", f"Comment: {comment}")
    return {"feedbackStatus": "SAVED", "placeRating": rating}

async def main():
    channel = create_insecure_channel("localhost:26500")
    worker = ZeebeWorker(channel, name="tourism-worker")
    worker.task(task_type="search-attractions")(search_attractions)
    worker.task(task_type="calculate-route")(calculate_route)
    worker.task(task_type="save-itinerary")(save_itinerary)
    worker.task(task_type="save-feedback")(save_feedback)
    banner("CAMUNDA WORKER", "Worker started",
           "Task types: search-attractions, calculate-route, save-itinerary, save-feedback",
           "Gateway: localhost:26500", "Waiting for jobs...")
    await worker.work()

if __name__ == "__main__":
    asyncio.run(main())
