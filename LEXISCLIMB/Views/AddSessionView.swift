import SwiftUI
import CoreData

struct AddSessionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var location: String = ""
    @State private var date: Date = Date()
    @State private var notes: String = ""
    @State private var routes: [ClimbRouteModel] = []
    @State private var showingAddRoute = false
    @State private var showingSaveSuccess = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Session Info Card
                        VStack(alignment: .leading, spacing: 20) {
                            SectionHeader(title: "Session Info", icon: "info.circle.fill")
                            
                            VStack(spacing: 16) {
                                // Location Field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Location")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(.morandiGray)
                                    
                                    HStack(spacing: 12) {
                                        Image(systemName: "mappin.circle.fill")
                                            .foregroundColor(.morandiTerracotta)
                                        
                                        TextField("Where did you climb?", text: $location)
                                            .textInputAutocapitalization(.words)
                                    }
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                                }
                                
                                // Date Picker
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Date")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(.morandiGray)
                                    
                                    HStack(spacing: 12) {
                                        Image(systemName: "calendar")
                                            .foregroundColor(.morandiBlue)
                                        
                                        DatePicker("", selection: $date, displayedComponents: .date)
                                            .labelsHidden()
                                        
                                        Spacer()
                                    }
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                                }
                                
                                // Notes Field
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Notes (optional)")
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .foregroundColor(.morandiGray)
                                    
                                    HStack(alignment: .top, spacing: 12) {
                                        Image(systemName: "note.text")
                                            .foregroundColor(.morandiMauve)
                                            .padding(.top, 4)
                                        
                                        TextField("How was your session?", text: $notes, axis: .vertical)
                                            .lineLimit(3...6)
                                    }
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Routes Card
                        VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                SectionHeader(title: "Routes Climbed", icon: "mountain.2.fill")
                                
                                Spacer()
                                
                                if !routes.isEmpty {
                                    Button(action: { showingAddRoute = true }) {
                                        HStack(spacing: 4) {
                                            Image(systemName: "plus.circle.fill")
                                            Text("Add")
                                        }
                                        .font(.subheadline)
                                        .foregroundColor(.morandiTerracotta)
                                    }
                                }
                            }
                            
                            if routes.isEmpty {
                                EmptyRoutesPlaceholder(onAdd: { showingAddRoute = true })
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(Array(routes.enumerated()), id: \.offset) { index, route in
                                        RoutePreviewCard(route: route) {
                                            routes.remove(at: index)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Save Button
                        Button(action: saveSession) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Save Session")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                        }
                        .buttonStyle(MorandiButtonStyle(backgroundColor: .morandiSage))
                        .disabled(location.isEmpty)
                        .opacity(location.isEmpty ? 0.6 : 1)
                        
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
            }
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.morandiGray)
                }
            }
            .sheet(isPresented: $showingAddRoute) {
                AddRouteSheetView(routes: $routes)
            }
        }
    }
    
    private func saveSession() {
        withAnimation {
            let newSession = ClimbSession(context: viewContext)
            newSession.id = UUID()
            newSession.date = date
            newSession.location = location
            newSession.notes = notes.isEmpty ? nil : notes
            
            for routeModel in routes {
                let newRoute = ClimbRoute(context: viewContext)
                newRoute.id = UUID()
                newRoute.name = routeModel.name
                newRoute.grade = routeModel.grade
                newRoute.type = routeModel.type
                newRoute.completed = routeModel.completed
                newRoute.attempts = Int32(routeModel.attempts)
                newRoute.notes = routeModel.notes.isEmpty ? nil : routeModel.notes
                newRoute.session = newSession
            }
            
            do {
                try viewContext.save()
                dismiss()
            } catch {
                let nsError = error as NSError
                print("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }
}

struct SectionHeader: View {
    let title: String
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.morandiSage)
            
            Text(title)
                .font(.headline)
                .foregroundColor(.morandiCharcoal)
        }
    }
}

struct EmptyRoutesPlaceholder: View {
    let onAdd: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.morandiSage.opacity(0.1))
                    .frame(width: 80, height: 80)
                
                Image(systemName: "mountain.2")
                    .font(.system(size: 32))
                    .foregroundColor(.morandiSage)
            }
            
            Text("No routes added yet")
                .font(.subheadline)
                .foregroundColor(.morandiGray)
            
            Button(action: onAdd) {
                HStack {
                    Image(systemName: "plus.circle.fill")
                    Text("Add Your First Route")
                }
                .font(.subheadline)
                .fontWeight(.medium)
            }
            .buttonStyle(MorandiSecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }
}

struct RoutePreviewCard: View {
    let route: ClimbRouteModel
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(route.completed ? Color.morandiSage.opacity(0.2) : Color.morandiTaupe.opacity(0.1))
                    .frame(width: 40, height: 40)
                
                Image(systemName: route.completed ? "checkmark" : "circle")
                    .font(.subheadline)
                    .foregroundColor(route.completed ? .morandiSage : .morandiTaupe)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(route.name.isEmpty ? "Unnamed Route" : route.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.morandiCharcoal)
                
                HStack(spacing: 8) {
                    if !route.grade.isEmpty {
                        Text(route.grade)
                            .font(.caption2)
                            .foregroundColor(.morandiTerracotta)
                    }
                    
                    Text(route.type)
                        .font(.caption2)
                        .foregroundColor(.morandiBlue)
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.morandiTaupe)
            }
        }
        .padding(12)
        .background(Color.morandiLinen.opacity(0.5))
        .cornerRadius(10)
    }
}

struct AddRouteSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var routes: [ClimbRouteModel]
    
    @State private var routeModel = ClimbRouteModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Route Info
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Route Info", icon: "info.circle.fill")
                            
                            // Name
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Name")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                TextField("Route name", text: $routeModel.name)
                                    .textInputAutocapitalization(.words)
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                            }
                            
                            // Type
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Type")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(ClimbRouteModel.routeTypes, id: \.self) { type in
                                            TypeSelectionButton(
                                                type: type,
                                                isSelected: routeModel.type == type
                                            ) {
                                                routeModel.type = type
                                            }
                                        }
                                    }
                                }
                            }
                            
                            // Grade
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Grade")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                Picker("Grade", selection: $routeModel.grade) {
                                    Text("No grade").tag("")
                                    ForEach(ClimbRouteModel.grades, id: \.self) { grade in
                                        Text(grade).tag(grade)
                                    }
                                }
                                .pickerStyle(.menu)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.morandiLinen.opacity(0.5))
                                .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Attempts & Status
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Progress", icon: "chart.bar.fill")
                            
                            // Attempts Stepper
                            HStack {
                                Text("Attempts")
                                    .foregroundColor(.morandiCharcoal)
                                
                                Spacer()
                                
                                HStack(spacing: 16) {
                                    Button(action: {
                                        if routeModel.attempts > 1 {
                                            routeModel.attempts -= 1
                                        }
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.morandiTaupe)
                                    }
                                    
                                    Text("\(routeModel.attempts)")
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.morandiCharcoal)
                                        .frame(width: 40)
                                    
                                    Button(action: {
                                        if routeModel.attempts < 20 {
                                            routeModel.attempts += 1
                                        }
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.morandiSage)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.morandiLinen.opacity(0.5))
                            .cornerRadius(12)
                            
                            // Completed Toggle
                            HStack {
                                HStack(spacing: 12) {
                                    Image(systemName: routeModel.completed ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(routeModel.completed ? .morandiSage : .morandiTaupe)
                                    
                                    Text("Completed")
                                        .foregroundColor(.morandiCharcoal)
                                }
                                
                                Spacer()
                                
                                Toggle("", isOn: $routeModel.completed)
                                    .tint(.morandiSage)
                            }
                            .padding()
                            .background(Color.morandiLinen.opacity(0.5))
                            .cornerRadius(12)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Notes
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Notes", icon: "note.text")
                            
                            TextField("Any notes about this route?", text: $routeModel.notes, axis: .vertical)
                                .lineLimit(3...6)
                                .padding()
                                .background(Color.morandiLinen.opacity(0.5))
                                .cornerRadius(12)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Route")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.morandiGray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        routes.append(routeModel)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(routeModel.name.isEmpty ? .morandiGray : .morandiTerracotta)
                    .disabled(routeModel.name.isEmpty)
                }
            }
        }
    }
}

struct TypeSelectionButton: View {
    let type: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(type)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .morandiCharcoal)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isSelected ? Color.morandiSage : Color.morandiLinen)
                .cornerRadius(20)
        }
    }
}

struct EditSessionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var session: ClimbSession
    
    @State private var location: String = ""
    @State private var date: Date = Date()
    @State private var notes: String = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Edit Session", icon: "pencil.circle.fill")
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Location")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                TextField("Location", text: $location)
                                    .textInputAutocapitalization(.words)
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Date")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                DatePicker("", selection: $date, displayedComponents: .date)
                                    .labelsHidden()
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                TextField("Notes", text: $notes, axis: .vertical)
                                    .lineLimit(3...6)
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                    }
                    .padding()
                }
            }
            .navigationTitle("Edit Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.morandiGray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.morandiTerracotta)
                }
            }
            .onAppear {
                location = session.location ?? ""
                date = session.date ?? Date()
                notes = session.notes ?? ""
            }
        }
    }
    
    private func saveChanges() {
        session.location = location
        session.date = date
        session.notes = notes.isEmpty ? nil : notes
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            let nsError = error as NSError
            print("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
}

struct AddRouteView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    let session: ClimbSession
    
    @State private var routeModel = ClimbRouteModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Route Info
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Route Info", icon: "info.circle.fill")
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Name")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                TextField("Route name", text: $routeModel.name)
                                    .textInputAutocapitalization(.words)
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Type")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(ClimbRouteModel.routeTypes, id: \.self) { type in
                                            TypeSelectionButton(
                                                type: type,
                                                isSelected: routeModel.type == type
                                            ) {
                                                routeModel.type = type
                                            }
                                        }
                                    }
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Grade")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                Picker("Grade", selection: $routeModel.grade) {
                                    Text("No grade").tag("")
                                    ForEach(ClimbRouteModel.grades, id: \.self) { grade in
                                        Text(grade).tag(grade)
                                    }
                                }
                                .pickerStyle(.menu)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.morandiLinen.opacity(0.5))
                                .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        // Progress
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Progress", icon: "chart.bar.fill")
                            
                            HStack {
                                Text("Attempts")
                                    .foregroundColor(.morandiCharcoal)
                                
                                Spacer()
                                
                                HStack(spacing: 16) {
                                    Button(action: {
                                        if routeModel.attempts > 1 {
                                            routeModel.attempts -= 1
                                        }
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.morandiTaupe)
                                    }
                                    
                                    Text("\(routeModel.attempts)")
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.morandiCharcoal)
                                        .frame(width: 40)
                                    
                                    Button(action: {
                                        if routeModel.attempts < 20 {
                                            routeModel.attempts += 1
                                        }
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.morandiSage)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.morandiLinen.opacity(0.5))
                            .cornerRadius(12)
                            
                            HStack {
                                HStack(spacing: 12) {
                                    Image(systemName: routeModel.completed ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(routeModel.completed ? .morandiSage : .morandiTaupe)
                                    
                                    Text("Completed")
                                        .foregroundColor(.morandiCharcoal)
                                }
                                
                                Spacer()
                                
                                Toggle("", isOn: $routeModel.completed)
                                    .tint(.morandiSage)
                            }
                            .padding()
                            .background(Color.morandiLinen.opacity(0.5))
                            .cornerRadius(12)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        Spacer(minLength: 20)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Route")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.morandiGray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        saveRoute()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(routeModel.name.isEmpty ? .morandiGray : .morandiTerracotta)
                    .disabled(routeModel.name.isEmpty)
                }
            }
        }
    }
    
    private func saveRoute() {
        let newRoute = ClimbRoute(context: viewContext)
        newRoute.id = UUID()
        newRoute.name = routeModel.name
        newRoute.grade = routeModel.grade
        newRoute.type = routeModel.type
        newRoute.completed = routeModel.completed
        newRoute.attempts = Int32(routeModel.attempts)
        newRoute.notes = routeModel.notes.isEmpty ? nil : routeModel.notes
        newRoute.session = session
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            let nsError = error as NSError
            print("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
}

struct EditRouteView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var route: ClimbRoute
    
    @State private var name: String = ""
    @State private var grade: String = ""
    @State private var type: String = "Top Rope"
    @State private var completed: Bool = false
    @State private var attempts: Int = 1
    @State private var notes: String = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.morandiCream.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Edit Route", icon: "pencil.circle.fill")
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Name")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                TextField("Route name", text: $name)
                                    .textInputAutocapitalization(.words)
                                    .padding()
                                    .background(Color.morandiLinen.opacity(0.5))
                                    .cornerRadius(12)
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Type")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 10) {
                                        ForEach(ClimbRouteModel.routeTypes, id: \.self) { routeType in
                                            TypeSelectionButton(
                                                type: routeType,
                                                isSelected: type == routeType
                                            ) {
                                                type = routeType
                                            }
                                        }
                                    }
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Grade")
                                    .font(.caption)
                                    .foregroundColor(.morandiGray)
                                
                                Picker("Grade", selection: $grade) {
                                    Text("No grade").tag("")
                                    ForEach(ClimbRouteModel.grades, id: \.self) { routeGrade in
                                        Text(routeGrade).tag(routeGrade)
                                    }
                                }
                                .pickerStyle(.menu)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.morandiLinen.opacity(0.5))
                                .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                        
                        VStack(alignment: .leading, spacing: 16) {
                            SectionHeader(title: "Progress", icon: "chart.bar.fill")
                            
                            HStack {
                                Text("Attempts")
                                    .foregroundColor(.morandiCharcoal)
                                
                                Spacer()
                                
                                HStack(spacing: 16) {
                                    Button(action: {
                                        if attempts > 1 { attempts -= 1 }
                                    }) {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.morandiTaupe)
                                    }
                                    
                                    Text("\(attempts)")
                                        .font(.title2)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.morandiCharcoal)
                                        .frame(width: 40)
                                    
                                    Button(action: {
                                        if attempts < 20 { attempts += 1 }
                                    }) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundColor(.morandiSage)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.morandiLinen.opacity(0.5))
                            .cornerRadius(12)
                            
                            HStack {
                                HStack(spacing: 12) {
                                    Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(completed ? .morandiSage : .morandiTaupe)
                                    
                                    Text("Completed")
                                        .foregroundColor(.morandiCharcoal)
                                }
                                
                                Spacer()
                                
                                Toggle("", isOn: $completed)
                                    .tint(.morandiSage)
                            }
                            .padding()
                            .background(Color.morandiLinen.opacity(0.5))
                            .cornerRadius(12)
                        }
                        .padding(20)
                        .background(Color.white.opacity(0.8))
                        .morandiCard()
                    }
                    .padding()
                }
            }
            .navigationTitle("Edit Route")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.morandiGray)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.morandiTerracotta)
                }
            }
            .onAppear {
                name = route.name ?? ""
                grade = route.grade ?? ""
                type = route.type ?? "Top Rope"
                completed = route.completed
                attempts = Int(route.attempts)
                notes = route.notes ?? ""
            }
        }
    }
    
    private func saveChanges() {
        route.name = name
        route.grade = grade
        route.type = type
        route.completed = completed
        route.attempts = Int32(attempts)
        route.notes = notes.isEmpty ? nil : notes
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            let nsError = error as NSError
            print("Unresolved error \(nsError), \(nsError.userInfo)")
        }
    }
}